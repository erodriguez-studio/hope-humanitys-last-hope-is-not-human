# HOPE

Godot 4.8 2.5D action platformer (3D visuals, side-view movement on the Z = 0 plane). `README.md` is the index of `docs/`; update the matching document when behavior changes.

- **Never generate anything on ElevenLabs without the user's explicit permission for that run.**
- Never push automatically. The version stays 0.1.0 until the user says otherwise.
- Modular and hierarchical everywhere: one folder and component per feature from the start, never flat, mirrored in `gamedata/`, `docs/`, `scenes/` and `tests/` (see `docs/architecture.md`).
- Gameplay code in `src/`, by ownership; shared code in `src/shared/`.
- Configurable values in `gamedata/<owner>/<feature>/*.csv`, not in scripts.
- Code, identifiers, docs and UI text are in English.
- Do not launch the game or run anything in `tests/` after changes. Run it only when the user asks, or as part of the `push` skill.
