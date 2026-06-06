#!/usr/bin/env bash
set -euo pipefail

SPK_SRC="$(cd "$(dirname "$0")/.." && pwd)"
BIN_DIR="$HOME/.local/bin"
MODEL_DIR="$HOME/.local/share/piper"
MODEL_URL="https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/ryan/medium/en_US-ryan-medium.onnx"
MODEL_FILE="$MODEL_DIR/en_US-ryan-medium.onnx"

echo "[1/4] Installing system packages..."
if command -v apt &>/dev/null; then
  sudo apt update && sudo apt install -y alsa-utils piper-tts 2>/dev/null || true
elif command -v pacman &>/dev/null; then
  sudo pacman -Sy --noconfirm alsa-utils piper-tts 2>/dev/null || true
elif command -v dnf &>/dev/null; then
  sudo dnf install -y alsa-utils piper-tts 2>/dev/null || true
fi

# Fallback: install piper binary manually if package not found
if ! command -v piper &>/dev/null; then
  echo "[!] piper not found via package manager. Installing binary..."
  PIPER_VER="2023.11.14-2"
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64) PIPER_URL="https://github.com/rhasspy/piper/releases/download/$PIPER_VER/piper_linux_x86_64.tar.gz" ;;
    aarch64) PIPER_URL="https://github.com/rhasspy/piper/releases/download/$PIPER_VER/piper_linux_aarch64.tar.gz" ;;
    *) echo "Unsupported arch: $ARCH"; exit 1 ;;
  esac
  curl -L "$PIPER_URL" | tar xz -C /tmp
  mkdir -p "$BIN_DIR"
  cp /tmp/piper/piper "$BIN_DIR/"
fi

echo "[2/4] Downloading voice model..."
mkdir -p "$MODEL_DIR"
if [ ! -f "$MODEL_FILE" ]; then
  curl -L "$MODEL_URL" -o "$MODEL_FILE"
else
  echo "Model already exists, skipping."
fi

echo "[3/4] Installing spk script..."
mkdir -p "$BIN_DIR"
cat > "$BIN_DIR/spk" << 'SPK'
#!/bin/bash
pkill -f "piper.*en_US-ryan-medium" 2>/dev/null
pkill aplay 2>/dev/null
TEXT=""
LENGTH_SCALE="1.3"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --length_scale) LENGTH_SCALE="$2"; shift 2 ;;
    --length_scale=*) LENGTH_SCALE="${1#*=}"; shift ;;
    *) TEXT="$1"; shift ;;
  esac
done
TMPFILE=$(mktemp /tmp/spk-XXXXXX.wav)
printf '%s' "$TEXT" \
  | piper \
    --model "$HOME/.local/share/piper/en_US-ryan-medium.onnx" \
    --length_scale "$LENGTH_SCALE" \
    --output_file "$TMPFILE" 2>/dev/null
aplay -B 500000 "$TMPFILE" 2>/dev/null
rm -f "$TMPFILE"
echo
SPK
chmod +x "$BIN_DIR/spk"

echo "[4/4] Adding ~/.local/bin to PATH..."
case "$SHELL" in
  *zsh)
    if ! grep -q '\.local/bin' "$HOME/.zshrc" 2>/dev/null; then
      echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
    fi ;;
  *bash)
    if ! grep -q '\.local/bin' "$HOME/.bashrc" 2>/dev/null; then
      echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
    fi ;;
esac

echo ""
echo "Done! Restart your shell or run: source ~/.$(basename $SHELL)rc"
echo "Then try: spk 'Hello, this is Piper speaking'"
