# speak-output-skill

Piper TTS voice output for AI agents. Reads responses aloud using neural text-to-speech.

## Install

```bash
npx skills add khanshifaul/speak-output-skill --skill speak-output
```

## Setup

```bash
bash ~/.agents/skills/speak-output/scripts/setup.sh
```

Installs Piper, voice model (en_US-ryan-medium), and `spk` shorthand command.

## Usage

```
spk "Hello world"              # default speed (--length_scale 1.15)
spk --length_scale 0.8 "Faster speech"
```

## Always-Active Mode

Add to `~/.claude/CLAUDE.md` to speak every response automatically (no trigger phrase needed):

```md
## Speak Output (TTS) — MUST FOLLOW — ALWAYS ACTIVE
ALL responses MUST be spoken aloud via Piper TTS.
1. Strip code/backticks — write natural spoken version (1-3 sentences)
2. Speak via `spk "text"`
3. Rate control: `spk --length_scale 0.8 "text"`
```

## Files

| File | Purpose |
|------|---------|
| `SKILL.md` | Agent skill instructions |
| `scripts/setup.sh` | One-command setup for new devices |
| `~/.local/bin/spk` | Speak command (installed by setup) |
