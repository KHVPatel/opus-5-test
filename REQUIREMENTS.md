# REQUIREMENTS — Milestone 1: One Playable Scene

**Project:** `platformer test` (working title)
**Document revision:** `Rev 1.0`
**Date:** 2026-12-01
**Status:** Agreed baseline. Do not modify during a model comparison.

> **Correction, 2026-12-01.** Applied before any implementation was scored, so the
> revision stays `Rev 1.0`. Two fixes. The `MOV-002` derived figures were recomputed
> from the engine's actual 60 Hz discrete integration instead of continuous calculus
> (they were about 4 % low), and `SET-006` now states that Godot's generated `.uid`
> files are expected. Neither fix changes a mandated constant, a coordinate, or an
> acceptance criterion.

---

## 0. How to read this document

This specification is **self-contained**. It assumes no knowledge of any conversation,
chat log, or prior design discussion. Everything needed to build the milestone is here.

- **Priority** is one of **Must** / **Should** / **Could**.
  - **Must** — the milestone is incomplete without it.
  - **Should** — expected, but its absence is a minor deduction rather than a failure.
  - **Could** — optional polish. Implement only if everything else is done.
- **Acceptance criteria** are written to be checked by *looking at the running game*,
  not by reading source code. Where a numeric value cannot be eyeballed, an
  in-game observable proxy is given alongside it.
- Requirement IDs (`MOV-001`, etc.) are **stable**. Never renumber them. If a
  requirement is withdrawn, mark it `WITHDRAWN` and leave the ID in place, so that
  notes and test results from earlier revisions still make sense.
- Coordinates follow Godot's 2D convention: **+X is right, +Y is DOWN.**
  Origin `(0, 0)` is the top-left corner of the level.

### Units and conventions

| Term | Meaning |
|---|---|
| px | Pixels in the 640 × 360 base viewport (not screen pixels) |
| unit | 16 px. Every authored position and size is a multiple of 16 px. |
| "surface" | The top face of a platform — the Y value the player stands on |
| "gap" | Horizontal empty space between two platforms, measured **edge to edge** |
| "top-left" | The corner of a rectangle with the smallest X and smallest Y |

> **Important for rectangles.** Godot's `RectangleShape2D` and the node that holds it are
> positioned by their **centre**, but this document authors every rectangle by its
> **top-left corner plus size**, because that is far easier for a human to verify.
> Convert with: `node_position = top_left + (size / 2)`.
> The tables in §5 give **both** values so there is nothing to get wrong.

---

## 1. Concept and intended feel

A small, single-screen-scrolling 2D side-scrolling platformer level. The player runs
and jumps rightward across a series of platforms separated by bottomless pits, and wins
by touching a marker at the far end.

**Intended feel: floaty and forgiving.** Closer to the original *Super Mario Bros.* than to
*Celeste*. Jumps spend a long time in the air (about 0.95 s from takeoff to landing on flat
ground), the player drifts slightly while airborne rather than stopping dead, and every gap
in the level is sized well within what a single jump can clear. The intent is that a player
who is moving and pressing jump at roughly the right moment succeeds. Failure should feel
like inattention, not like a missed frame.

**This milestone is deliberately tiny.** It exists to produce something playable that can be
tested end to end. Mechanics that are not listed in §3–§11 are **not** part of it; see §13.

---

## 2. Project setup

### SET-001 — Engine version · *Must*
The project uses **Godot 4.7**, Forward+ renderer, and **GDScript** (not C#).

**Acceptance:** The project opens in Godot 4.7 with no import errors and no errors or
warnings printed to the Output panel on launch. No `.cs` files exist.

### SET-002 — Display configuration · *Must*
`project.godot` sets:

| Setting | Value |
|---|---|
| `display/window/size/viewport_width` | `640` |
| `display/window/size/viewport_height` | `360` |
| `display/window/size/window_width_override` | `1280` |
| `display/window/size/window_height_override` | `720` |
| `display/window/stretch/mode` | `canvas_items` |
| `display/window/stretch/aspect` | `keep` |
| `rendering/environment/defaults/default_clear_color` | `#202436` |

`aspect` **must** be `keep`, not `expand`. With `expand`, a differently-shaped window
reveals more of the world, which would make the camera behave differently on different
machines and invalidate any comparison between implementations.

**Acceptance:** The game launches in a 1280 × 720 window. Resizing the window adds black
bars rather than revealing more level. The area behind the level is dark navy.

### SET-003 — Main scene · *Must*
`res://scenes/main.tscn` is set as the project's main scene
(`application/run/main_scene`).

**Acceptance:** Pressing **F5** in the editor, or running an exported build, starts the
playable level directly with no menu and no extra clicks.

### SET-004 — Physics tick rate · *Must*
`physics/common/physics_ticks_per_second` remains at Godot's default of **60**.

All movement must be computed in `_physics_process(delta)` using `delta`, never in
`_process()`. This is what makes the exact numbers in §3 reproducible.

**Acceptance:** The player moves at the same speed and jumps to the same height
regardless of the monitor's refresh rate or frame rate.

### SET-005 — Input map · *Must*
`project.godot` defines exactly these four input actions, with exactly these names:

| Action name | Keys |
|---|---|
| `move_left` | `A`, `Left` arrow |
| `move_right` | `D`, `Right` arrow |
| `jump` | `Space`, `W`, `Up` arrow |
| `restart` | `R` |

Action names are part of the specification. Do not invent alternatives such as
`ui_left`, `player_jump`, or `left`. Godot's built-in `ui_*` actions must not be used
for gameplay.

**Acceptance:** In **Project → Project Settings → Input Map**, the four actions appear with
the listed keys. All listed keys work in game. No other custom actions exist.

### SET-006 — File and node structure · *Must*
The project contains exactly these authored files:

```
res://
├── project.godot
├── icon.svg                  (already present; unchanged)
├── scenes/
│   ├── main.tscn             the level
│   └── player.tscn           reusable player scene
└── scripts/
    ├── main.gd               attached to Main
    └── player.gd             attached to Player
```

Two scripts only. Do not add further scripts, autoloads, singletons, custom
`Resource` classes, or plugins.

Godot 4.4+ additionally writes a `.uid` sidecar next to every script
(`scripts/player.gd.uid`, `scripts/main.gd.uid`). Those are engine-generated rather
than authored, and Godot's own guidance is to commit them. Their presence is expected
and is **not** a deviation from the tree above.

**Acceptance:** The FileSystem panel matches the tree above. `scripts/` contains exactly
two `.gd` files. **Project → Project Settings → Globals** lists no autoloads.

### SET-007 — Required node types · *Must*
These node types are mandatory, because substituting others changes how the game feels
for reasons unrelated to implementation quality.

| Element | Node type |
|---|---|
| Player | `CharacterBody2D` |
| Platforms and boundary walls | `StaticBody2D` |
| Exit marker | `Area2D` |
| Kill zone | `Area2D` |
| Camera | `Camera2D` |
| UI root | `CanvasLayer` |
| Win message | `Label` |
| Coloured rectangles | `ColorRect` |

In particular the player **must not** be a `RigidBody2D`, `AnimatableBody2D`, or a plain
`Node2D` with hand-rolled collision, and platforms must not be a `TileMap` /
`TileMapLayer`.

**Acceptance:** The Scene panel shows the node types above.

### SET-008 — Collision layers · *Must*
Three collision layers are used, named in **Project Settings → Layer Names → 2D Physics**:

| Layer | Name | Used by |
|---|---|---|
| 1 | `world` | Platforms, boundary walls |
| 2 | `player` | Player |
| 3 | `triggers` | Exit marker, kill zone |

| Node | `collision_layer` | `collision_mask` |
|---|---|---|
| Platforms, walls | 1 | *(none)* |
| Player | 2 | 1 |
| Exit, KillZone | 3 | 2 |

**Acceptance:** The three layers are named in Project Settings, and each node's Inspector
shows the layer/mask values above.

---

## 3. Player controls and movement

> All eight values below are **mandatory and exact**. They are not suggestions, defaults,
> or starting points for tuning. Every implementation of this specification must use these
> same numbers so that all implementations feel identical to play.

### MOV-001 — Movement constants · *Must*

| Constant | Value | Meaning |
|---|---|---|
| `RUN_SPEED` | `160.0` px/s | Maximum horizontal speed |
| `ACCELERATION` | `800.0` px/s² | Horizontal acceleration while on the floor |
| `FRICTION` | `800.0` px/s² | Horizontal deceleration while on the floor, no input |
| `AIR_ACCELERATION` | `500.0` px/s² | Horizontal acceleration while airborne |
| `AIR_FRICTION` | `200.0` px/s² | Horizontal deceleration while airborne, no input |
| `GRAVITY` | `650.0` px/s² | Downward acceleration |
| `JUMP_VELOCITY` | `-300.0` px/s | Vertical velocity applied at the moment of jumping |
| `MAX_FALL_SPEED` | `500.0` px/s | Terminal downward velocity |

These must be declared as `@export` variables or `const`s at the top of
`scripts/player.gd` with these exact names, so a human reader can find and check them
in one place.

**`GRAVITY` must be set explicitly to 650.** Do **not** read
`ProjectSettings.get_setting("physics/2d/default_gravity")`, which is `980` in Godot and
would make the game roughly 50 % less floaty than specified.

**Acceptance:** `scripts/player.gd` contains all eight names with exactly these values,
near the top of the file.

### MOV-002 — Derived behaviour (what the numbers produce) · *Must*
The constants in MOV-001 produce the following. These are the real test of whether the
movement was implemented correctly, not just copied.

These figures are **measured from the engine's 60 Hz physics tick**, not from idealised
continuous formulas. Godot integrates velocity before position each tick, and the tick a
jump starts on skips gravity, so real values run about 4 % above the textbook ones. Do
not "correct" the MOV-001 constants to make the textbook numbers come out.

| Quantity | Value | How to observe it in game |
|---|---|---|
| Time to reach full run speed | 0.20 s | From a standstill, the player visibly ramps up over about a fifth of a second rather than snapping to full speed |
| Time from takeoff to jump apex | 0.467 s | — |
| Jump height (rise of the player's feet) | **72 px** | The player can land on a surface 48 px higher, and **cannot** reach one 96 px higher |
| Total airtime, flat ground to flat ground | 0.950 s | A full jump takes noticeably under a second but clearly longer than half a second |
| Max horizontal distance in one jump at full speed | ≈ 152 px | The player clears the level's widest 80 px gap with obvious room to spare |

**Acceptance:** All five observable checks in the right-hand column hold.

### MOV-003 — Horizontal movement · *Must*
Holding `move_left` or `move_right` accelerates the player toward `RUN_SPEED` in that
direction, at `ACCELERATION` when `is_on_floor()` is true and `AIR_ACCELERATION`
otherwise. Releasing both decelerates toward zero at `FRICTION` on the floor and
`AIR_FRICTION` in the air. Holding both at once results in no horizontal input.

**Acceptance:**
1. Tapping and releasing a direction on the ground brings the player to a stop with a
   short, visible slide — not an instant halt.
2. Releasing the direction mid-jump lets the player drift onward noticeably further than
   the same release on the ground.
3. Holding left and right simultaneously makes the player decelerate to a stop.

### MOV-004 — Jumping · *Must*
When `jump` is **newly pressed** and `is_on_floor()` is true, the player's vertical
velocity is set to `JUMP_VELOCITY`.

- A jump requires a **fresh press**. Holding `jump` down must not cause a second jump on
  landing, and must not cause continuous bouncing.
- Jump height is **fixed**. Releasing `jump` early must not shorten the jump.
- The player must not be able to jump while airborne.

**Acceptance:**
1. Holding the jump key down continuously: the player jumps exactly once, lands, and
   stays on the ground.
2. Tapping jump for the briefest possible moment produces the same height as holding it
   for the whole jump.
3. Pressing jump at the apex of a jump, or while falling into a pit, does nothing.

### MOV-005 — Gravity and falling · *Must*
While not on the floor, `GRAVITY * delta` is added to vertical velocity each physics tick,
clamped so downward velocity never exceeds `MAX_FALL_SPEED`.

**Acceptance:** A long fall visibly stops speeding up partway down rather than
accelerating without limit.

### MOV-006 — Movement is applied via `move_and_slide()` · *Must*
The player's position is updated by setting `velocity` and calling `move_and_slide()`.
Position must not be assigned directly, and collisions must not be resolved by hand.

**Acceptance:** The player cannot be pushed into or through any platform. Walking into the
side of a raised platform stops the player cleanly with no jitter, sinking, or visible
overlap.

### MOV-007 — Player size and spawn · *Must*

| Property | Value |
|---|---|
| Collision shape | `RectangleShape2D`, size **16 × 24** px, centred on the Player node |
| Spawn position (`Player.position` in `main.tscn`) | **(64, 272)** |

Spawn is 4 px above the surface of `Ground_A` (whose surface is at `y = 288`) so that the
player settles onto the ground on the first physics tick instead of starting already
overlapping it.

**Acceptance:** On starting the game the player appears standing on the leftmost ground
platform, near the left edge of the view, not moving and not sinking.

---

## 4. Camera

### CAM-001 — Camera follows the player smoothly · *Must*
A single `Camera2D` is a child of the Player node, with:

| Property | Value |
|---|---|
| `position_smoothing_enabled` | `true` |
| `position_smoothing_speed` | `5.0` |
| `zoom` | `(1, 1)` |

**Acceptance:** The camera trails the player with a brief, smooth lag when the player
starts and stops running. It does not snap instantly, and it does not visibly wobble or
overshoot.

### CAM-002 — Camera is clamped to the level bounds · *Must*
The `Camera2D` has limits set to the level's exact bounds:

| Property | Value |
|---|---|
| `limit_left` | `0` |
| `limit_top` | `0` |
| `limit_right` | `1920` |
| `limit_bottom` | `360` |

Because the level is 360 px tall and the viewport is 360 px tall, **the camera does not
scroll vertically at all** — it only scrolls horizontally. This is intentional: it keeps
the whole level height visible at every moment and removes an entire class of camera bug
from the milestone.

**Acceptance:**
1. At the start of the level the player is left of centre on screen, and no empty space is
   visible beyond the level's left edge.
2. At the far right end the player is right of centre, and no empty space is visible
   beyond the level's right edge.
3. Jumping never moves the view up or down. The top and bottom of the level stay fixed on
   screen throughout.

### CAM-003 — Camera survives respawn · *Should*
After the player dies and respawns (see `DTH-002`), the camera returns to the start of the
level. A smooth pan back is acceptable; so is an instant cut. What is not acceptable is the
camera lagging so far behind that the player is off screen, or ending up outside the
level's limits.

**Acceptance:** Falling into the last pit before the exit and respawning leaves the player
visible on screen within one second, with no empty space beyond the level edge.

---

## 5. Level layout

The level is **1920 × 360 px** — exactly three screens wide and one screen tall.

> Every position below is authored on a 16 px grid. The **top-left** and **size** columns
> are the human-readable truth; the **node position** column is the same rectangle
> expressed as a centre point, which is what Godot's Inspector wants.

### LVL-001 — Platform geometry · *Must*
`main.tscn` contains exactly these ten `StaticBody2D` platforms, with these exact names:

| # | Node name | Top-left (x, y) | Size (w, h) | Node position (centre) | Surface Y | Spans X |
|---|---|---|---|---|---|---|
| 1 | `Ground_A` | (0, 288) | (288, 72) | (144, 324) | 288 | 0 → 288 |
| 2 | `Plat_B` | (352, 288) | (160, 72) | (432, 324) | 288 | 352 → 512 |
| 3 | `Plat_C` | (576, 240) | (128, 16) | (640, 248) | 240 | 576 → 704 |
| 4 | `Plat_D` | (768, 192) | (128, 16) | (832, 200) | 192 | 768 → 896 |
| 5 | `Plat_E` | (960, 192) | (112, 16) | (1016, 200) | 192 | 960 → 1072 |
| 6 | `Plat_F` | (1152, 240) | (128, 16) | (1216, 248) | 240 | 1152 → 1280 |
| 7 | `Plat_G` | (1360, 288) | (128, 72) | (1424, 324) | 288 | 1360 → 1488 |
| 8 | `Ground_H` | (1568, 288) | (352, 72) | (1744, 324) | 288 | 1568 → 1920 |
| 9 | `Wall_Left` | (-32, 0) | (32, 384) | (-16, 192) | — | boundary |
| 10 | `Wall_Right` | (1920, 0) | (32, 384) | (1936, 192) | — | boundary |

Platforms 1, 2, 7 and 8 are 72 px tall, reaching the bottom of the level, so they read as
solid ground. Platforms 3–6 are 16 px thick and float with open air beneath them.

Platforms 9 and 10 are **invisible boundary walls** (no `ColorRect` child). They exist so
that a player running off the left or right end of the level is stopped rather than falling
to a confusing death just past the finish line.

**Acceptance:**
1. The Scene panel shows all ten `StaticBody2D` nodes with the names above.
2. Running hard into the left end of the level and the right end of the level stops the
   player. Neither can be walked off.
3. The two walls are invisible in game.

### LVL-002 — Gap schedule · *Must*
The eight platforms form a left-to-right route with seven gaps. Every gap is a bottomless
pit — falling into any of them is fatal.

| Gap | Between | Width | Height change | Difficulty note |
|---|---|---|---|---|
| 1 | `Ground_A` → `Plat_B` | 64 px | level | easiest, teaches the jump |
| 2 | `Plat_B` → `Plat_C` | 64 px | **up** 48 px | first climb |
| 3 | `Plat_C` → `Plat_D` | 64 px | **up** 48 px | second climb |
| 4 | `Plat_D` → `Plat_E` | 64 px | level | short breather at the top |
| 5 | `Plat_E` → `Plat_F` | 80 px | **down** 48 px | widest gap, but descending |
| 6 | `Plat_F` → `Plat_G` | 80 px | **down** 48 px | widest gap, descending |
| 7 | `Plat_G` → `Ground_H` | 80 px | level | widest gap on the flat, final jump |

**Acceptance:** Measured in the editor, each gap's edge-to-edge width matches the table.

### LVL-003 — Every jump is comfortably achievable · *Must*
The layout obeys these design rules, which are derived from the MOV-001 constants:

| Rule | Limit | Why |
|---|---|---|
| Max gap on level ground | **80 px** | 53 % of the ≈152 px maximum jump distance |
| Max gap combined with a 48 px rise | **64 px** | Climbing eats into the available airtime |
| Max step-up in a single jump | **48 px** | 67 % of the 72 px jump height |

Worked check for the hardest jump in the level (gap 2 or 3: cross 64 px while rising
48 px): the player's feet are at or above 48 px of height from 0.200 s to 0.733 s after
takeoff. At `RUN_SPEED`, by 0.733 s the player has travelled 117 px horizontally. The jump
needs 64 px of gap plus 8 px to get the player's centre over the far edge — 72 px. That
leaves **45 px of margin**, roughly 60 % more distance than required.

**Acceptance:** A competent player can complete the level without dying. Every single jump
in the level can be cleared from a standing start *next to* the gap edge while holding the
direction — none requires a long run-up, a pixel-perfect takeoff point, or a late jump off
the very edge of a platform.

### LVL-004 — Exit marker · *Must*
An `Area2D` named `Exit` sits on `Ground_H` near the right end of the level.

| Property | Value |
|---|---|
| Top-left | (1824, 240) |
| Size | 32 × 48 px |
| Node position (centre) | (1840, 264) |

Its base rests exactly on `Ground_H`'s surface at `y = 288`.

**Acceptance:** A gold rectangle is visible standing on the final ground platform. It is
the brightest thing on screen. The player can reach it by walking right.

### LVL-005 — Kill zone · *Must*
An `Area2D` named `KillZone` spans the entire level width below the visible area.

| Property | Value |
|---|---|
| Top-left | (0, 384) |
| Size | 1920 × 64 px |
| Node position (centre) | (960, 416) |

It is 24 px below the bottom of the view, so the player is fully off screen before dying.

**Acceptance:** Falling into any of the seven pits triggers a death. Death happens within
about one second of leaving the platform, and only after the player has disappeared off
the bottom of the screen.

### LVL-006 — Level completion time · *Should*
A player who knows the route completes the level in **30 to 60 seconds**.

**Acceptance:** Timed with a stopwatch on a confident run, the result falls in that range.
(The minimum possible is about 12 seconds of pure running, so a comfortable first-time run
landing in the 30–60 s band is the realistic target.)

---

## 6. Collisions

### COL-001 — Platforms are solid from every direction · *Must*
All eight platforms and both walls block the player on all sides. There are no one-way or
pass-through platforms in this milestone.

**Acceptance:** Jumping up into the underside of `Plat_C`, `Plat_D`, `Plat_E` or `Plat_F`
from below stops the player. The player's head does not pass through.

### COL-002 — Floor detection is reliable · *Must*
`is_on_floor()` is true whenever the player is resting on any platform surface, and false
while airborne.

**Acceptance:**
1. Standing still on every one of the eight platforms, the player can jump.
2. The player never jitters, vibrates, or slowly sinks while standing still.
3. Walking from `Plat_D` onto `Plat_E` across gap 4 and back does not produce a frame where
   a jump is refused while the player is clearly standing on something.

### COL-003 — Visuals align with collision · *Must*
Every visible rectangle matches its collision shape in position and size, within 1 px.

**Acceptance:** Turning on **Debug → Visible Collision Shapes** and running the game, the
cyan collision outlines sit exactly on the edges of the coloured rectangles. The player
lands with its feet on the visible top edge of each platform, not floating above it or
sunk into it.

---

## 7. Success and failure

### WIN-001 — Touching the exit wins · *Must*
When the player's body enters the `Exit` area, the level is won. Use `Area2D`'s
`body_entered` signal.

**Acceptance:** Walking into the gold rectangle immediately triggers the win state.

### WIN-002 — Won state is stable · *Must*
Once won, the level stays won. The player can no longer die, and the win cannot be
re-triggered.

**Acceptance:**
1. After winning, the message does not flicker, duplicate, or disappear.
2. After winning, the player cannot fall into a pit and die. (Freezing player input on win
   is the simplest way to guarantee this and is acceptable.)

### DTH-001 — Falling into a pit kills the player · *Must*
When the player's body enters `KillZone`, the player dies.

**Acceptance:** Falling into each of the seven pits in turn results in a death each time.

### DTH-002 — Death respawns instantly at the start · *Must*
On death the player is moved back to the spawn position **(64, 272)** with velocity reset
to zero. There is no pause, no fade, no death animation, and no screen message. The level
itself is unchanged.

**Acceptance:**
1. Falling into a pit puts the player back on the starting platform with no perceptible
   delay.
2. The respawned player is stationary, not carrying the downward velocity from the fall.
3. The exit marker and all platforms are still present and unchanged after a respawn.
4. Ten deaths in a row behave identically to the first.

### DTH-003 — Death outside a pit is not possible · *Must*
Pits are the only hazard. There are no spikes, enemies, projectiles, timers, fall-damage
rules, or out-of-bounds deaths other than `KillZone`.

**Acceptance:** Standing still anywhere, or running into any wall or platform edge
repeatedly, never kills the player.

---

## 8. Restart

### RST-001 — Manual restart key · *Must*
Pressing `restart` (`R`) at any time returns the level to its exact starting state: player
at spawn, stationary, win message hidden, won state cleared.

Reloading the scene with `get_tree().reload_current_scene()` is acceptable and is the
simplest correct implementation.

**Acceptance:**
1. Pressing `R` mid-run puts the player back at the start.
2. Pressing `R` *after winning* clears the win message and makes the level playable again.
3. Pressing `R` repeatedly in quick succession does not produce errors in the Output panel.

### RST-002 — No on-screen restart hint · *Must*
The restart key is deliberately **not** advertised on screen. This is an intentional
decision for this milestone, not an oversight. Do not add hint text, a help overlay, or a
controls legend.

**Acceptance:** No text about restarting, or about controls generally, appears in game.

---

## 9. Placeholder visuals

### VIS-001 — Solid colours only, no image assets · *Must*
Every visible game element is a solid-colour rectangle drawn with `ColorRect`. The project
imports **no** new image, texture, font, audio, or shader files. The existing `icon.svg`
stays as the project icon and is not used in gameplay.

**Acceptance:** The FileSystem panel contains no image files other than `icon.svg`. No
`Sprite2D`, `AnimatedSprite2D`, `Polygon2D`, or custom `_draw()` call is used for game
elements.

### VIS-002 — Palette · *Must*

| Element | Colour | Hex |
|---|---|---|
| Background (window clear colour) | dark navy | `#202436` |
| Platforms and ground | mid grey | `#7D8798` |
| Player | bright blue | `#49A6F0` |
| Exit marker | gold | `#FFD23F` |
| Win message text | white | `#FFFFFF` |
| Boundary walls | *(invisible — no `ColorRect`)* | — |

The palette is ordered by brightness on purpose — background darkest, exit brightest — so
every element stays distinguishable in greyscale and under the common forms of colour
blindness. The exit is the brightest thing on screen so the goal reads instantly.

**Acceptance:** Colours sampled from a screenshot match the hex values above.

### VIS-003 — Rendering order · *Must*
The player renders in front of platforms. Nothing visually obscures the player.

**Acceptance:** Standing in front of any platform, the blue player rectangle is fully
visible and is not clipped or hidden.

---

## 10. User interface

### UI-001 — Win message · *Must*
A `Label` named `WinLabel` inside a `CanvasLayer` named `UI` displays the text
**`Level Complete`** when the level is won.

| Property | Value |
|---|---|
| Visible at start | `false` |
| Position | Horizontally centred; vertically in the upper third of the screen |
| Colour | `#FFFFFF` |
| Font | Godot's default (no font file is imported) |

Because it lives in a `CanvasLayer`, the label must not scroll with the camera.

**Acceptance:**
1. No text is visible when the game starts.
2. Touching the exit makes `Level Complete` appear, centred horizontally.
3. The label stays put on screen and is legible against the dark background.

### UI-002 — No other UI · *Must*
There is no death counter, no timer, no score, no lives display, no pause menu, no title
screen, and no settings screen.

**Acceptance:** `Level Complete` is the only text that ever appears in game.

---

## 11. Technical constraints

### TEC-001 — Clean console · *Must*
Launching, playing to a win, dying several times, and restarting produces **no** errors or
warnings in Godot's Output or Debugger panels.

**Acceptance:** The Output panel is empty of errors and warnings after a full session that
includes at least three deaths, one win, and two manual restarts.

### TEC-002 — Code readability · *Must*
The code must be readable by someone who is still learning to program.

- All eight movement constants grouped at the top of `player.gd` with their exact names.
- Functions short and single-purpose. No function longer than about 30 lines.
- Comments explain **why**, not what. No commented-out code left behind.
- `snake_case` for variables and functions, `PascalCase` for node names, as is standard in
  Godot and GDScript.
- No magic numbers in the movement code — reference the named constants instead.

**Acceptance:** A reader unfamiliar with the project can find every tunable number in one
place, and can follow the player script top to bottom without needing to jump between
files.

### TEC-003 — Static typing · *Should*
Variables and function signatures use GDScript type hints
(`var velocity_x: float = 0.0`, `func _physics_process(delta: float) -> void:`).

**Acceptance:** Function parameters and return types are annotated throughout both scripts.

### TEC-004 — No external dependencies · *Must*
No addons, plugins, third-party scripts, asset-library imports, or network access. The
project runs from a clean clone with nothing but Godot 4.7 installed.

**Acceptance:** No `addons/` directory exists. Cloning the repository and opening it in
Godot 4.7 yields a running game with no additional setup.

### TEC-005 — Repository hygiene · *Must*
`.godot/` stays git-ignored (it already is). No build artefacts, exports, `.tmp` files, or
editor-state files are committed.

**Acceptance:** `git status` is clean after opening and running the project in Godot.

---

## 12. Explicitly excluded from Milestone 1

These are **out of scope**. Implementing any of them is **scope creep** and counts against
an implementation, even if the result is objectively nicer. The whole point of the
milestone is to be small enough to finish and playtest.

| ID | Excluded |
|---|---|
| EXC-001 | Variable jump height (hold for higher) |
| EXC-002 | Coyote time and jump buffering |
| EXC-003 | Double jump, wall jump, dash, crouch, ledge grab |
| EXC-004 | Spikes, enemies, projectiles, moving platforms, breakable platforms |
| EXC-005 | Collectables, score, combo, health, lives |
| EXC-006 | Checkpoints and mid-level respawn |
| EXC-007 | Sound effects and music |
| EXC-008 | Sprites, animation, particles, screen shake, squash and stretch |
| EXC-009 | Title screen, pause menu, settings, level select, multiple levels |
| EXC-010 | Save files, persistence, high scores |
| EXC-011 | Gamepad, touch, or remappable controls |
| EXC-012 | Parallax backgrounds, lighting, shaders, post-processing |
| EXC-013 | Tilemaps and tilesets |
| EXC-014 | Multiplayer or networking of any kind |
| EXC-015 | Unit tests or a test framework (this milestone is validated by playtesting) |

---

## 13. Future backlog

Not part of Milestone 1. Recorded here so the ideas are not lost, and roughly ordered by
how much they would improve the game per unit of effort. **No implementation should touch
anything in this section.**

### Next up — movement feel
| ID | Item | Note |
|---|---|---|
| BL-001 | Variable jump height | Cut vertical velocity when `jump` is released early. The single biggest feel improvement available, and only a few lines. |
| BL-002 | Coyote time | ~0.1 s window to still jump after leaving a ledge. Invisible to players, but makes near-misses feel fair. |
| BL-003 | Jump buffering | ~0.1 s window so a jump pressed just before landing still fires. |
| BL-004 | Faster fall than rise | Multiply gravity while descending for a snappier arc without losing the floaty rise. |

### Then — content and challenge
| ID | Item | Note |
|---|---|---|
| BL-005 | Static spike hazards | Needs a decision on whether they use the existing `KillZone` logic or their own. |
| BL-006 | Moving platforms | `AnimatableBody2D` carries a `CharacterBody2D` correctly in Godot 4. |
| BL-007 | Patrolling enemy | First thing that needs real state handling. |
| BL-008 | Collectables and a counter | Gives the level a secondary objective. |
| BL-009 | Checkpoints | Only worth it once levels are longer than one screen's worth of challenge. |
| BL-010 | Double jump | Changes every gap and height in the level — revisit layout rules in LVL-003 if adopted. |

### Then — presentation
| ID | Item | Note |
|---|---|---|
| BL-011 | Real sprites and animation | Idle / run / jump / fall at minimum. |
| BL-012 | Sound effects | Jump, land, death, win. Cheap and very high impact on feel. |
| BL-013 | Juice | Landing squash, dust puffs, screen shake on death. |
| BL-014 | Convert platforms to a TileMapLayer | Worth doing once levels get big enough that placing rectangles by hand is painful. |
| BL-015 | Parallax background | |

### Then — structure
| ID | Item | Note |
|---|---|---|
| BL-016 | Title screen and pause menu | |
| BL-017 | Multiple levels and progression | |
| BL-018 | Death counter and run timer | Cut from Milestone 1's UI; easy to add back. |
| BL-019 | On-screen controls hint | Cut from Milestone 1 deliberately (see RST-002). |
| BL-020 | Gamepad support | |

---

## 14. Unresolved questions

These do **not** block implementation. An implementer should proceed using the stated
default and record the assumption.

| ID | Question | Default to use for now |
|---|---|---|
| OQ-001 | Is there a shared Git remote for the two of you, or is this local only? | Assume local only. No remote operations. |
| OQ-002 | Which specific models will be compared, and therefore what branch names? | Use `impl/<model-name>` (see §15). |
| OQ-003 | Does the second milestone already have a direction, which might change what is worth keeping flexible here? | Assume not. Build for the spec as written, not for imagined future needs. |
| OQ-004 | Should the project eventually target pixel-art resolution (e.g. 320 × 180) rather than 640 × 360? | Keep 640 × 360. Revisit when real art exists. |
| OQ-005 | Is the floaty 0.95 s airtime actually right, once played? | Ship it as specified, judge it during playtesting, and change it in a later revision if it feels wrong. |

> If answering one of these would change the agreed requirements, **ask first.** The
> requirements must stay frozen for the duration of a comparison.

---

## 15. Comparison protocol

This specification exists to be handed to several different AI coding models so their
implementations can be compared. For the comparison to mean anything, the following rules
apply.

### Rule 1 — Requirements are frozen during a comparison
Once the first implementation begins, this document is read-only. If a genuine problem is
found, finish the round first, then issue `Rev 1.1` and **re-run every model**. Never
compare an implementation built against `Rev 1.0` with one built against `Rev 1.1`.

### Rule 2 — Identical starting point for every model
Each model starts from the same committed baseline: the empty Godot 4.7 project plus
`REQUIREMENTS.md`, `BUILD_PROMPT.md`, and `EVALUATION.md`. No model sees another model's
work, and no model sees the conversation that produced this document.

### Rule 3 — One branch per model
```bash
# Once, to establish the baseline:
git add -A
git commit -m "Baseline: empty Godot 4.7 project + Milestone 1 requirements (Rev 1.0)"
git tag baseline-rev1.0

# For each model:
git checkout -b impl/<model-name> baseline-rev1.0
# ... that model implements the spec, then:
git add -A
git commit -m "impl(<model-name>): Milestone 1 against REQUIREMENTS.md Rev 1.0"
```

Suggested branch names: `impl/opus-5`, `impl/sonnet-5-5`, `impl/gpt-5`, `impl/gemini-3`.

### Rule 4 — Never overwrite another model's work
Each implementation lives only on its own branch. Never commit one model's code onto
another's branch, and never force-push over an implementation branch. To compare:

```bash
git diff impl/opus-5 impl/gemini-3 -- scripts/
```

### Rule 5 — Record the same facts for every implementation
For each one, record: **model name and version**, **requirements revision** (`Rev 1.0`),
**date**, **implementation summary**, **documented assumptions**, **known issues**, and
**full `EVALUATION.md` results**. Use the record template in `EVALUATION.md` §4.

### Rule 6 — Evaluate identically
Run the complete `EVALUATION.md` checklist against every implementation, in the same order,
on the same machine. Ideally score the objective section before playing for feel, so
first impressions don't colour the pass/fail checks.

---

## Appendix A — Summary of confirmed decisions

Every item below was explicitly decided, not assumed.

| Area | Decision |
|---|---|
| Dimension | 2D side-scroller |
| Engine | Godot 4.7, Forward+, GDScript |
| Feel | Floaty and forgiving |
| Abilities | Run left/right + single fixed-height jump. Nothing else. |
| Goal | Touch the exit marker at the far right |
| Failure | Falling into pits. Nothing else. |
| Respawn | Instant, at the level start, no pause or message |
| On win | `Level Complete` message, manual restart with `R` |
| Camera | Smooth follow, clamped to level bounds, horizontal scroll only |
| Scene size | 1920 × 360 px — three screens wide, one tall |
| Visuals | Solid-colour rectangles, no image assets |
| UI | Win message only |
| Physics values | Exact and mandatory, identical across all implementations |
| Level layout | Exact coordinates, identical across all implementations |
| Code structure | Prescribed files and node types |
| Difficulty | Generous — 80 px maximum gap against a ≈152 px maximum jump |
| Comparison | Git branch per model from a tagged baseline |

## Appendix B — Quick numeric reference

```
Level             1920 × 360 px, 3 screens wide
Viewport           640 × 360 px, canvas_items / keep
Grid unit           16 px
Player              16 × 24 px, spawns at (64, 272)

RUN_SPEED          160.0 px/s
ACCELERATION       800.0 px/s²     (ground)
FRICTION           800.0 px/s²     (ground)
AIR_ACCELERATION   500.0 px/s²
AIR_FRICTION       200.0 px/s²
GRAVITY            650.0 px/s²     (NOT Godot's default 980)
JUMP_VELOCITY     -300.0 px/s
MAX_FALL_SPEED     500.0 px/s

Time to apex       0.467 s   (measured at 60 Hz)
Jump height           72 px   (measured at 60 Hz)
Total airtime      0.950 s   (measured at 60 Hz)
Max jump distance    152 px   (measured at 60 Hz)
Max gap used          80 px   (53 % of maximum)
Max step-up           48 px   (67 % of jump height)

Platform surfaces   y = 192, 240, 288
Camera limits       0, 0, 1920, 360
Kill plane          y = 384
```

*End of REQUIREMENTS.md — Rev 1.0*
