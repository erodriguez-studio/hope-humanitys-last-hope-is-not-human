---
name: normalize-audio
description: Normalize downloaded or generated audio to HOPE's common loudness base before it enters the game. Use whenever a sound effect or music file is added or replaced, or when the user says "normaliza", "normalizar audios" or that sounds have different volumes.
---

# Normalizing audio

Every sound enters the game at the same base. Loudness in the mix is then set in decibels from `gamedata/`, never by re-editing the file.

## Base

| Kind | Target | Output |
|---|---|---|
| `sfx` | -20 LUFS, loudest 400 ms | mono 16-bit WAV, silence trimmed |
| `music` | -16 LUFS, integrated | OGG Vorbis |

Peaks never exceed -1 dBFS. Only gain is applied: no compression or limiting.

## Steps

1. Keep the downloaded original untouched.
2. Write the normalized copy into the project, in its owner's folder:

        python3 -I .claude/skills/normalize-audio/normalize.py sfx <download> <output>.wav
        python3 -I .claude/skills/normalize-audio/normalize.py music <download> <output>.ogg

3. Report the printed line. If it says `SHORT of target`, the sound is too spiky to reach the base with gain alone: tell the user and let them choose between that level and another take.
4. Put the playback level in the owner's CSV as `volume_db`, starting at `0` for new effects, and tune it there with the user.

This never generates audio. Generating on ElevenLabs needs the user's explicit permission for that run.
