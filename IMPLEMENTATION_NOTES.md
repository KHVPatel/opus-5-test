# Implementation Notes

**Model:** Claude Sonnet 5.5 (`claude-sonnet-5-5`)
**Requirements revision:** Rev 1.0
**Date:** 2026-12-01

## Summary
A one-screen-tall, three-screens-wide platformer level built as hand-authored `.tscn` files. `scenes/main.tscn` holds the eight platforms, two invisible walls, the `Exit` and `KillZone` areas, the `Player` instance and the `UI/WinLabel`. `scenes/player.tscn` holds the `CharacterBody2D`, its 16 x 24 collision shape, a blue `ColorRect` and the `Camera2D`. `scripts/player.gd` owns movement (constants at the top, one small function per concern) and `respawn()`. `scripts/main.gd` only decides win, death and restart; its signal connections are made in the scene, not in code. Player is declared with `class_name Player` so `main.gd` can call `respawn()` with static typing.

## Assumptions
- `project.godot` already had `aspect="expand"`; I changed it to `keep` as SET-002 requires.
- `class_name Player` is added to `player.gd`. It is not a new script or autoload, so I judged it within SET-006.
- The player remembers its own spawn position in `_ready()` (the value placed in `main.tscn`, 64, 272) instead of repeating the coordinates in code.
- Win freezes the player with `set_physics_process(false)` (allowed by WIN-002). Death and win handlers both ignore events once the level is won.
- `R` is handled in `_unhandled_input` with `reload_current_scene()`; held-key echo events are not filtered because `is_action_pressed` on a reload simply restarts again.
- The camera calls `reset_smoothing()` on respawn (instant cut, permitted by CAM-003).
- Platform and player `ColorRect`s are children of their bodies, named `Rect`/`Body`; `CollisionShape2D` children use the default name. Names of those children were not specified.
- The win label is centred by a full-width anchor plus centred text alignment, at y = 56 (upper third). Default font size is used.
- The unused `body` parameters of the signal handlers are prefixed with `_` to avoid warnings. Both triggers only mask the player layer, so no body filtering is needed.
- The Jolt 3D and d3d12 lines already in `project.godot` were left alone.
- I did not commit; the repository was left with the work uncommitted.

## Deviations
None.

## How to run
1. Install Godot 4.7 (standard build, not .NET).
2. Clone the repository, open Godot, choose Import, and select `project.godot`.
3. Press F5. The level starts immediately in a 1280 x 720 window.

Controls: `A`/`D` or Left/Right move; `Space`/`W`/Up jump; `R` restarts.

## How to test
1. **Launch:** Output panel stays empty on start. Project Settings > Input Map shows the four actions; Layer Names > 2D Physics shows `world`, `player`, `triggers`; Globals shows no autoloads.
2. **Collision alignment:** Debug > Visible Collision Shapes, then run. Outlines should sit on every rectangle edge.
3. **Jump height (72 px):** Stand on `Ground_A` next to the 48 px climb at `Plat_C` (reach it from `Plat_B`) and confirm you land on it. A 96 px step is not present in the level; to confirm the limit, temporarily place a `StaticBody2D` surface 96 px above a platform in the editor and verify it cannot be reached (do not commit this). Alternatively watch Remote scene tree > Player > `position:y` and note the minimum while jumping on flat ground: it is 72 px above standing height.
4. **One jump per press:** Hold Space on flat ground. The player jumps once and stays down.
5. **Fixed height:** Tap versus hold Space; the arc is identical.
6. **Camera:** Run right: view scrolls horizontally only and never shows space past x = 0 or x = 1920. Jumping never moves the view vertically.
7. **Walls:** Run into both ends of the level; you stop.
8. **Death:** Fall into each pit; you reappear at the start, stationary, with no delay. Camera cuts back to the start.
9. **Win:** Walk into the gold rectangle; `Level Complete` appears centred. Press `R`; message clears and play resumes.
10. **Console:** After at least three deaths, a win and two restarts, Output has no errors or warnings.

I also ran a headless bot (kept outside the repo) that holds right and jumps at the edge of every platform; it completed the level in about 11 s with no deaths and no console output.

## Known issues
- I have not played the game by hand with a real keyboard or window; verification was a headless Godot run (clean import and launch, a bot that reached the exit). Visual items (colours, label position, camera feel, collision outline alignment) were checked only by reading the scene values, not by sight.
- The derived figures in MOV-002 (72 px, 0.95 s, etc.) were not independently measured beyond the bot reaching every ledge.
- Rapidly mashing `R` is expected to be clean but was not stress-tested.
- Test step 3's 96 px check requires a temporary editor edit because the level contains no such step.
