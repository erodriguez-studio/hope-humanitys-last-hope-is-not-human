---
name: push
description: Rules for pushing HOPE, with its version and changelog. Use when the user asks for "push", "sube los cambios" or "sube a main", and before any git push. Never push automatically; every push is confirmed first.
---

# Pushing HOPE

## 1. Never push automatically

- **Don't run `git push`** unless the user explicitly asks for it in that message.
- Only a message that explicitly says **push** or **sube a main** counts. "dale", "listo", "excelente", "hazlo" or "adelante" mean implement, **not** push. If in doubt, ask.
- A push requested in an earlier message doesn't authorize later changes: each push needs its own request.
- Committing doesn't imply pushing. Finishing a task doesn't imply pushing.
- If you think a push would be a good idea, say so in one line and wait.

## 2. Always confirm the version first

Review what will be published (`git log origin/main..HEAD`, `git diff origin/main --stat` and anything uncommitted; before the first push `origin/main` doesn't exist, so review everything) and propose the version type, even if the user already asked for the push. Reply in the user's language:

> Changes: <short summary>
> Version: **patch** — 0.1.0 → 0.1.1 (reason in one line)
> Changelog: · <note 1> · <note 2>
> Push with that version?

Wait for confirmation: the user can choose another type or change the notes.

The version stays at `0.1.0` until the user says otherwise: offer to keep it too, and then add the notes to the existing entry. It stays at `0.x.y` until the user decides on `1.0.0`; what would be a major bumps the minor.

| Type | When | Example |
|---|---|---|
| **minor** | New stage, enemy, weapon, ability or screen, or a big change (redesign, incompatible saved progress) | `0.1.0 → 0.2.0` |
| **patch** | Fixes, balance tweaks, art, sound or text touch-ups | `0.1.0 → 0.1.1` |

## 3. Once confirmed

1. Set `config/version` in `project.godot`, and the version in `README.md`.
2. Add the notes to `CHANGELOG.md`, which groups versions by minor series, newest first: a `## 0.1.x` heading with every `### <version> — <YYYY-MM-DD>` (today) of that series below it. A new version goes at the top of its series; a new minor opens a new series above the others. The game only shows the version number.
   - Notes are in English, in the player's words.
   - **Very brief**, one per improvement, with no technical details.
   - **Never technical or security information**: no keys, emails, internal URLs, file or service names, or personal data.
   - If nothing is visible to the player, a single generic note ("Improvements and fixes.").
3. Run the verification. If it fails, stop and say so.

        /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/stages/playthrough.tscn
        /Applications/Godot.app/Contents/MacOS/Godot --headless --fixed-fps 60 --path . res://tests/player/weapon/cannon.tscn

4. Commit, including the version and changelog. Don't add untracked files that aren't part of the change.
5. `git push` as the **last, separate step**, never chained with the commit: the user may write "wait" at the last moment.
