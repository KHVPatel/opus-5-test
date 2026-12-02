# Implementation Notes

**Model:** Claude Opus 5 (`claude-opus-5`), via Claude Code
**Requirements revision:** Rev 1.0
**Date:** 2026-12-01
**Branch:** `impl/opus-5` (cut from tag `baseline-rev1.0`)

> **Read this first if you are comparing models.** I also wrote `REQUIREMENTS.md`, so I
> knew the intent behind the spec in ways a model reading it cold does not. Treat this run
> as a *control* — a test of whether the specification is buildable as written — rather
> than as a fair score against the other implementations.

## Summary

A complete Milestone 1 implementation: one 1920 x 360 px scrolling level, ten
`StaticBody2D` platforms (eight walkable, two invisible boundary walls), seven bottomless
pits, a gold `Area2D` exit on the final platform, and a full-width `Area2D` kill zone below
the view.

The player is a `CharacterBody2D` moved with `move_and_slide()` in `_physics_process`, with
all eight mandated movement constants declared as `const` at the top of `scripts/player.gd`.
`scripts/main.gd` owns everything that is about the level rather than the player: the win
state, the respawn, and the restart key. The camera is a `Camera2D` child of the player with
smoothing enabled and limits set to the level bounds, which — because the level and the
viewport are both 360 px tall — means it scrolls horizontally only.

Two scripts, two scenes, no autoloads, no addons, no image assets. Everything visible is a
`ColorRect`.

## Assumptions

Nine decisions the specification did not settle.

1. **Constants are `const`, not `@export`.** `MOV-001` permitted either. `const` in
   `CONSTANT_CASE` is idiomatic GDScript, whereas `@export var RUN_SPEED` would be a
   *variable* in `CONSTANT_CASE` and so would contradict `TEC-002`'s naming rule. `const`
   also matches the agreed decision that these values are fixed rather than tunable.
2. **`class_name Player` was added** to `player.gd` so that `main.gd` can statically type
   its player reference and satisfy `TEC-003`. A script class is not a custom `Resource`
   class, so `SET-006`'s restriction is unaffected.
3. **The spawn point is read from the scene, not duplicated in code.** `main.gd` takes
   `_spawn_position` from wherever the `Player` node sits in `main.tscn`, rather than
   repeating `(64, 272)` as a constant. Moving the player in the editor therefore moves the
   respawn point too, with no second copy to keep in sync.
4. **`WinLabel` font size is 24.** `UI-001` fixed the font (Godot's default) and the colour
   but not the size. The default 16 px is small in a 640 x 360 viewport. Set with
   `theme_override_font_sizes`, so no font file is imported.
5. **Signals are connected in `main.gd`'s `_ready()`**, not in the editor's Node panel.
   Editor connections are arguably more idiomatic Godot, but connecting in code means
   everything the script reacts to can be found by reading one file.
6. **Winning halts the player's `_physics_process`.** `WIN-002` explicitly allowed freezing
   input as a way to guarantee the player cannot die after winning; `freeze_for_win()` is
   that. Nothing un-freezes the player, because `RST-001` reloads the whole scene.
7. **Visual `ColorRect`s use `mouse_filter = IGNORE`** so they cannot intercept input.
   Irrelevant for a keyboard-only game, but it costs nothing and avoids a surprise later.
8. **Collision layers are written as bitmask integers.** `SET-008` lists *layer numbers*;
   the scene files store bit values, so "layer 3" is `collision_layer = 4` and "mask 2" is
   `collision_mask = 2`. In the Inspector these show as the checkboxes the spec describes.
9. **Restart is guarded by an `_is_restarting` flag**, so mashing `R` cannot ask the scene
   tree to reload several times in one frame (`A6.12`).

## Deviations

**None in the implementation.** All eight constants, all ten platform coordinates, both
area positions, the spawn point, the palette, the input map and the file layout are exactly
as specified.

**One inaccuracy found in the specification itself.** The derived-behaviour table in
`MOV-002` was computed with continuous calculus, but the game integrates discretely at
60 Hz, and semi-implicit Euler overshoots slightly. Measured against a tick-exact
simulation of the shipped code:

| Quantity | `MOV-002` says | Actually | Delta |
|---|---|---|---|
| Jump height | 69 px | **71.75 px** | +2.75 px (+4.0 %) |
| Time to apex | 0.46 s | 0.467 s | +0.007 s |
| Total airtime | 0.92 s | 0.950 s | +0.030 s |
| Max jump distance | ≈148 px | 152 px | +4 px |

I implemented the spec as written and did **not** adjust the constants to hit 69 px. Every
*observable* acceptance criterion in `MOV-002` still holds: a 48 px ledge is reachable, a
96 px ledge is not (71.75 is comfortably below 96), airtime is between 0.5 s and 1 s, and
the 80 px gaps clear with obvious room. Only the numeric column is off.

This matters for scoring: an evaluator who measures jump height precisely will get 71.75 px
and could mark the check FAIL on a correct implementation. **Recommendation:** amend the
`MOV-002` table to the measured values before any model is scored.

## How to run

Requires **Godot 4.7** (developed and verified on 4.7.2-stable). No other dependencies.

```bash
git clone <repo> && cd platformer-test
git checkout impl/opus-5
```

Open `project.godot` in Godot 4.7 and press **F5**. The level starts immediately — there is
no menu.

| Action | Keys |
|---|---|
| Move left | `A`, Left arrow |
| Move right | `D`, Right arrow |
| Jump | `Space`, `W`, Up arrow |
| Restart | `R` |

Run from the exit of the level: move right, jumping the seven gaps, and touch the gold
rectangle. Falling into a pit returns you to the start instantly.

## How to test

### Playtest (covers most of `EVALUATION.md` Part A)

1. **Completability** — walk right and clear all seven gaps to the gold marker.
   `Level Complete` appears. This is check `A5.7`, the most important one.
2. **Jump is fixed-height, single** — hold `Space` down continuously. The player must jump
   exactly once and then stay grounded, never bounce (`A3.4`). A one-frame tap must reach
   the same height as a long hold (`A3.5`).
3. **No coyote time** — walk off a ledge and press jump a moment later. Nothing should
   happen (`A3.7`).
4. **Floatiness** — a full jump should take noticeably under a second but clearly over half
   a second.
5. **Respawn** — fall into each of the seven pits. You return to the start instantly and
   **stationary**; if the implementation forgot to zero velocity you would drop through the
   starting platform (`A6.5`).
6. **Camera** — jump repeatedly. The view must never move vertically (`A8.5`). At both ends
   of the level, no empty space should be visible past the edge (`A8.3`, `A8.4`).
7. **Boundary walls** — run hard into the far left and far right ends. You stop rather than
   falling into a void (`A5.4`, `A5.5`).
8. **Restart after winning** — win, then press `R`. The message clears and the level is
   playable again (`A6.11`). Mash `R` and check the Output panel stays empty (`A6.12`).

### Hard-to-see checks

- **Visual/collision alignment (`A4.3`, `COL-003`)** — turn on
  **Debug → Visible Collision Shapes** and run. The cyan outlines must sit exactly on the
  edges of the grey rectangles. This is the check that catches the centre-vs-top-left
  rectangle mistake.
- **Gravity is 650, not 980 (`A2.3`)** — open `scripts/player.gd` and read the `GRAVITY`
  constant. Confirm nothing calls `get_gravity()` or reads
  `physics/2d/default_gravity`.
- **Camera limits (`A8.6`)** — select `Player/Camera2D` in `main.tscn` and confirm the four
  limits read `0 / 0 / 1920 / 360`.
- **Platform coordinates (`A5.2`)** — select each platform and compare its `position` with
  the "node position (centre)" column of `LVL-001`.
- **Frame-rate independence (`SET-004`)** — cap the frame rate
  (**Project Settings → Application → Run → Max FPS**) to 30, then 144. Jump height must
  not change.

### Automated verification already performed

Rather than only eyeballing it, I verified the build two ways:

1. **Headless engine runs** — `godot --headless --import` and
   `godot --headless --quit-after 240` both exit 0 with an entirely silent console, which
   covers `TEC-001` and `A9.5`.
2. **Scripted playthrough in the real engine** — a temporary `SceneTree` script instanced
   `main.tscn`, placed the player standing at each gap's lip with zero velocity (the
   harshest realistic case: no run-up), pressed jump, and asserted it landed on the far
   platform at the expected surface height. All seven gaps passed. The same script verified
   that falling into a pit respawns at `(64, 276)` with zero velocity, that touching the
   exit shows `WinLabel`, and that a won player is frozen and can no longer fall.

   The script was deleted before committing, since `SET-006` fixes the file list. It is
   reproducible from the "Deviations" table's methodology if you want to re-run it.

## Known issues

1. **The `MOV-002` numbers in the spec are ~4 % optimistic** — see Deviations. This is a
   specification bug, not an implementation bug, but it will bite whoever scores `A2`.
2. **Not verified by a human playing it.** Everything above was validated headlessly and by
   scripted input. The physics, geometry, collision, win, death and respawn are all
   confirmed in the real engine, but nobody has yet felt whether 0.95 s of airtime is
   *pleasant*. `OQ-005` stays open, and Part B of `EVALUATION.md` cannot be filled in from
   my testing.
3. **The level is functional rather than interesting.** Two climbs, a flat breather, two
   descents, a flat finish. It is a correct ramp that satisfies every rule in `LVL-003`, but
   it is not good level design and was never meant to be.
4. **`AIR_FRICTION` of 200 px/s² is very low**, which is deliberate — it is most of the
   "floaty" feel — but it means releasing the direction mid-jump barely slows you. Players
   used to tighter platformers may read this as unresponsive rather than floaty.
5. **Scene files were hand-authored**, not produced by the editor. They load and run
   cleanly, but Godot will rewrite them with UIDs and normalised property ordering the first
   time it saves them, so expect a large no-op diff on the first editor save.
6. **Fixed-height jump plus no coyote time is unforgiving in a way the generous gaps hide.**
   Nothing in the level exposes it, but it is the first thing I would expect a playtester to
   complain about, and `BL-001`/`BL-002` are the backlog items that fix it.
7. **Godot generated `scripts/*.gd.uid` files** that `SET-006`'s file tree does not mention.
   Godot 4.4+ creates a `.uid` sidecar for every script, and Godot's own guidance is to
   commit them, so they are committed here. But `SET-006` says the project contains
   "exactly these authored files", so a strict evaluator would mark `A1.11` and `A1.12`
   FAIL for *every* Godot 4.7 implementation. **Second recommendation for `Rev 1.1`:** note
   in `SET-006` that engine-generated `.uid` files are expected and should be committed.
