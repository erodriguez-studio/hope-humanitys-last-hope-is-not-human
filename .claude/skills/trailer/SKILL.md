---
name: trailer
description: Make a short HOPE gameplay trailer (about 30 s) from several scenes with background music. Use ONLY when the user explicitly asks for a trailer or types /trailer. Never start it on your own, not after finishing a feature and not as part of another task.
---

# HOPE trailer

Run only on an explicit request. Reply in the user's language; on-screen text is in English.

## 1. Agree on the take

Ask only what the request didn't already say:

- **Footage:** the user plays and records (default, looks best), or you script the shots.
- **Length:** 30 s by default. **Format:** 1920x1080, 60 fps, MP4 (ask only if it's for vertical social media).
- **Stages and highlights** to show.

Work outside the repo, in `~/Movies/HOPE_trailer/` (`raw/`, `work/`, `out/`). Never commit video, and never overwrite an earlier trailer in `out/`.

## 2. Footage

**The user plays.** Launching the game for this is allowed, because they asked for it. One file per take:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path <repo> --resolution 1920x1080 --fixed-fps 60 --write-movie ~/Movies/HOPE_trailer/raw/take_01.avi
```

Movie Maker mode records picture and game audio. It can play slower than real time while recording; the video still comes out at normal speed. The file is finished when the game is closed normally. If the user already has their own recordings in `raw/`, use those.

**You script the shots.** Keep the scripts in the scratchpad, not in the repo (`tests/tools/capture.gd` and `tests/stages/tour.gd` are useful references). Renders must not steal focus or show a window.

**Clean audio.** To lay the soundtrack over the takes, the game's music must not be in them. Set the music `volume_db` values in the relevant `gamedata/` CSVs to `-80` only while recording, then restore the exact previous values (never with `git checkout`: the files may hold uncommitted work).

## 3. Structure (30 s)

| Time | Content |
|---|---|
| 0–4 s | HOPE title, fade in |
| 4–12 s | Movement and shooting in 2–3 stages |
| 12–22 s | Enemies, items and upgrades, faster cuts |
| 22–27 s | Boss, switching to boss music |
| 27–30 s | Logo and closing text |

Pick moments by extracting frames from each take and looking at them. Cuts of 1–3 s, on the beat. Skip menus, deaths and idle walking. Don't spoil the ending or later bosses unless asked.

## 4. Music

Use what the game has (`find scenes -name '*music.ogg'`): a stage track, then boss music for the climax. Keep game effects well under the music. Fade out over the last second and finish with `loudnorm` (about -14 LUFS).

**Never generate music, voice or images on ElevenLabs** without the user's explicit permission for that run.

## 5. Edit and deliver

Use `ffmpeg` (`trim`, `xfade`, `drawtext`, `amix`, `loudnorm`). Keep the edit as a script in `work/` so changes don't start over. Output `out/hope_trailer_vNN.mp4`.

Before delivering, check duration and resolution with `ffprobe` and look at frames from every cut. Then give the path and a short shot list.
