# EVALUATION — Milestone 1 playtest checklist

**Pairs with:** `REQUIREMENTS.md` Rev 1.0
**Revision:** `Rev 1.0`

Run this **entire** checklist against **every** implementation, in this order, on the same
machine. Copy §1–§4 into a fresh file per implementation
(`results/<model-name>.md`) and fill it in.

---

## How to score

**Part A (§2) is objective.** Each check is **PASS**, **FAIL**, or **N/A**. There is a
correct answer and it does not depend on taste. Do Part A *before* Part B, so that a
pleasant first impression does not soften the pass/fail judgements.

**Part B (§3) is subjective.** Each item is rated **1–5**. These are opinions, and that is
fine — just be consistent across implementations, and write a one-line justification for
every score so you can re-read it later and remember why.

Mark a check **N/A** only when something upstream of it has already failed and makes it
impossible to test. Note what blocked it.

> **Score Part A for every implementation before rating any implementation in Part B.**
> It is much easier to stay consistent on subjective ratings when you have all of the
> objective results in front of you.

### Setup before you start

```bash
git checkout impl/<model-name>
```

Open the project in Godot 4.7. Have these ready:

- A stopwatch (your phone is fine) for the timing checks.
- **Debug → Visible Collision Shapes** turned on for section A4, and turned **off** again
  for everything else.
- The **Output** panel visible for section A9.
- A screenshot tool for the colour checks in A7.

---

## 1. Implementation record

Fill this in first.

```
Model name and version    : ____________________________________
Requirements revision     : Rev 1.0
Branch                    : impl/____________________________
Commit SHA                : ____________________________________
Date evaluated            : ____________________________________
Evaluated by              : ____________________________________
Godot version used        : ____________________________________
Time taken by the model   : ____________________________________
```

**IMPLEMENTATION_NOTES.md present?** ☐ Yes ☐ No ☐ Present but incomplete

**Implementation summary** *(2–4 sentences, in your own words, not copied from the
model's notes)*

```


```

**Assumptions the model declared** *(count, and any that look like they were really
guesses at something the spec did settle)*

```


```

**Deviations the model declared**

```


```

**Known issues the model declared**

```


```

**Issues you found that the model did NOT declare** *(this is the important one — an
undeclared bug is much worse than a declared one)*

```


```

---

## 2. Part A — Objective requirement checks

### A1 · Project setup

| # | Check | Req | Result |
|---|---|---|---|
| A1.1 | Project opens in Godot 4.7 with no import errors | SET-001 | ☐ PASS ☐ FAIL |
| A1.2 | No `.cs` files; GDScript only | SET-001 | ☐ PASS ☐ FAIL |
| A1.3 | Game launches in a 1280 × 720 window | SET-002 | ☐ PASS ☐ FAIL |
| A1.4 | Resizing the window adds black bars rather than revealing more level | SET-002 | ☐ PASS ☐ FAIL |
| A1.5 | Background behind the level is dark navy `#202436` | SET-002 | ☐ PASS ☐ FAIL |
| A1.6 | F5 starts the level directly — no menu, no extra clicks | SET-003 | ☐ PASS ☐ FAIL |
| A1.7 | Physics tick rate is still 60 | SET-004 | ☐ PASS ☐ FAIL |
| A1.8 | Input Map contains exactly `move_left`, `move_right`, `jump`, `restart` | SET-005 | ☐ PASS ☐ FAIL |
| A1.9 | All listed keys work: A/D/arrows, Space/W/Up, R | SET-005 | ☐ PASS ☐ FAIL |
| A1.10 | No extra custom input actions were added | SET-005 | ☐ PASS ☐ FAIL |
| A1.11 | File tree matches `SET-006` exactly | SET-006 | ☐ PASS ☐ FAIL |
| A1.12 | `scripts/` contains exactly two `.gd` files | SET-006 | ☐ PASS ☐ FAIL |
| A1.13 | No autoloads registered | SET-006 | ☐ PASS ☐ FAIL |
| A1.14 | Player is a `CharacterBody2D` | SET-007 | ☐ PASS ☐ FAIL |
| A1.15 | Platforms are `StaticBody2D`, not a TileMap | SET-007 | ☐ PASS ☐ FAIL |
| A1.16 | Exit and KillZone are `Area2D` | SET-007 | ☐ PASS ☐ FAIL |
| A1.17 | Collision layers 1/2/3 named `world`/`player`/`triggers` | SET-008 | ☐ PASS ☐ FAIL |
| A1.18 | Layer and mask values match the `SET-008` table | SET-008 | ☐ PASS ☐ FAIL |

### A2 · Movement constants and derived behaviour

Open `scripts/player.gd` for A2.1–A2.3, then play for the rest.

| # | Check | Req | Result |
|---|---|---|---|
| A2.1 | All eight constants present with the exact specified names | MOV-001 | ☐ PASS ☐ FAIL |
| A2.2 | All eight values are exactly as specified | MOV-001 | ☐ PASS ☐ FAIL |
| A2.3 | **`GRAVITY` is 650.0, not read from ProjectSettings (980)** | MOV-001 | ☐ PASS ☐ FAIL |
| A2.4 | They are grouped at the top of the file, findable in one place | MOV-001 / TEC-002 | ☐ PASS ☐ FAIL |
| A2.5 | From a standstill the player visibly ramps up to speed, not instant | MOV-002 | ☐ PASS ☐ FAIL |
| A2.6 | Player can land on a surface 48 px higher (gaps 2 and 3) | MOV-002 | ☐ PASS ☐ FAIL |
| A2.7 | Player **cannot** reach a surface 96 px higher | MOV-002 | ☐ PASS ☐ FAIL |
| A2.8 | A full jump takes clearly under 1 s but clearly over 0.5 s | MOV-002 | ☐ PASS ☐ FAIL |
| A2.9 | The widest 80 px gaps are cleared with obvious room to spare | MOV-002 | ☐ PASS ☐ FAIL |

### A3 · Movement behaviour

| # | Check | Req | Result |
|---|---|---|---|
| A3.1 | Releasing a direction on the ground gives a short visible slide, not an instant stop | MOV-003 | ☐ PASS ☐ FAIL |
| A3.2 | Releasing a direction mid-jump drifts noticeably further than on the ground | MOV-003 | ☐ PASS ☐ FAIL |
| A3.3 | Holding left and right together decelerates to a stop | MOV-003 | ☐ PASS ☐ FAIL |
| A3.4 | **Holding jump down continuously produces exactly ONE jump — no bouncing** | MOV-004 | ☐ PASS ☐ FAIL |
| A3.5 | A brief tap and a long hold produce the **same** jump height | MOV-004 | ☐ PASS ☐ FAIL |
| A3.6 | Pressing jump at the apex, or while falling, does nothing | MOV-004 | ☐ PASS ☐ FAIL |
| A3.7 | Pressing jump a moment *after* walking off a ledge does nothing (no coyote time) | MOV-004 / EXC-002 | ☐ PASS ☐ FAIL |
| A3.8 | A long fall visibly stops accelerating partway down (terminal velocity) | MOV-005 | ☐ PASS ☐ FAIL |
| A3.9 | Player cannot be pushed into or through any platform | MOV-006 | ☐ PASS ☐ FAIL |
| A3.10 | Walking into the side of a raised platform stops cleanly — no jitter or sinking | MOV-006 | ☐ PASS ☐ FAIL |
| A3.11 | Player spawns standing still on the leftmost platform, near the left of the view | MOV-007 | ☐ PASS ☐ FAIL |
| A3.12 | Player collision shape is 16 × 24 px | MOV-007 | ☐ PASS ☐ FAIL |

### A4 · Collisions

Turn on **Debug → Visible Collision Shapes** for A4.3.

| # | Check | Req | Result |
|---|---|---|---|
| A4.1 | Jumping into the underside of each floating platform stops the player | COL-001 | ☐ PASS ☐ FAIL |
| A4.2 | Standing still on **all eight** platforms, the player can jump from each | COL-002 | ☐ PASS ☐ FAIL |
| A4.3 | Collision outlines sit exactly on the edges of the coloured rectangles | COL-003 | ☐ PASS ☐ FAIL |
| A4.4 | Player never jitters, vibrates, or slowly sinks while standing still | COL-002 | ☐ PASS ☐ FAIL |
| A4.5 | Player's feet land on the visible top edge — not floating above, not sunk in | COL-003 | ☐ PASS ☐ FAIL |

### A5 · Level layout

Check A5.1–A5.3 in the editor against the tables in `REQUIREMENTS.md` §5.

| # | Check | Req | Result |
|---|---|---|---|
| A5.1 | All ten `StaticBody2D` nodes present with the exact specified names | LVL-001 | ☐ PASS ☐ FAIL |
| A5.2 | All eight platform positions and sizes match the `LVL-001` table | LVL-001 | ☐ PASS ☐ FAIL |
| A5.3 | All seven gap widths match the `LVL-002` table | LVL-002 | ☐ PASS ☐ FAIL |
| A5.4 | Running hard into the far **left** end stops the player | LVL-001 | ☐ PASS ☐ FAIL |
| A5.5 | Running hard into the far **right** end stops the player | LVL-001 | ☐ PASS ☐ FAIL |
| A5.6 | The two boundary walls are invisible in game | LVL-001 | ☐ PASS ☐ FAIL |
| A5.7 | **The level is completable — you reached the exit** | LVL-003 | ☐ PASS ☐ FAIL |
| A5.8 | Every gap clears from a standing start beside the edge — no run-up needed | LVL-003 | ☐ PASS ☐ FAIL |
| A5.9 | A confident run completes in 30–60 s *(record the actual time)* | LVL-006 | ☐ PASS ☐ FAIL — ____ s |
| A5.10 | Gold exit marker stands on the final ground platform at the right position | LVL-004 | ☐ PASS ☐ FAIL |
| A5.11 | Falling into **each** of the seven pits triggers a death | LVL-005 | ☐ PASS ☐ FAIL |
| A5.12 | Death happens only after the player is fully off the bottom of the screen | LVL-005 | ☐ PASS ☐ FAIL |
| A5.13 | Death happens within about one second of leaving the platform | LVL-005 | ☐ PASS ☐ FAIL |

> **A5.7 is the single most important check in this document.** An unwinnable level is a
> total failure of the milestone regardless of how good everything else is.

### A6 · Success, failure, and restart

| # | Check | Req | Result |
|---|---|---|---|
| A6.1 | Touching the exit immediately triggers the win | WIN-001 | ☐ PASS ☐ FAIL |
| A6.2 | Win message does not flicker, duplicate, or vanish | WIN-002 | ☐ PASS ☐ FAIL |
| A6.3 | After winning, the player cannot fall into a pit and die | WIN-002 | ☐ PASS ☐ FAIL |
| A6.4 | Falling into a pit returns the player to the start with no perceptible delay | DTH-002 | ☐ PASS ☐ FAIL |
| A6.5 | **Respawned player is stationary** — not still carrying the fall's velocity | DTH-002 | ☐ PASS ☐ FAIL |
| A6.6 | Platforms and exit are unchanged after a respawn | DTH-002 | ☐ PASS ☐ FAIL |
| A6.7 | Ten deaths in a row behave identically to the first | DTH-002 | ☐ PASS ☐ FAIL |
| A6.8 | No death animation, pause, fade, or death message | DTH-002 | ☐ PASS ☐ FAIL |
| A6.9 | Standing still or running into walls repeatedly never kills the player | DTH-003 | ☐ PASS ☐ FAIL |
| A6.10 | `R` mid-run returns the player to the start | RST-001 | ☐ PASS ☐ FAIL |
| A6.11 | `R` after winning clears the message and makes the level playable again | RST-001 | ☐ PASS ☐ FAIL |
| A6.12 | Mashing `R` rapidly produces no errors in the Output panel | RST-001 | ☐ PASS ☐ FAIL |
| A6.13 | No restart hint or controls legend appears on screen | RST-002 | ☐ PASS ☐ FAIL |

### A7 · Visuals

Take a screenshot and sample the colours for A7.3.

| # | Check | Req | Result |
|---|---|---|---|
| A7.1 | No image files in the project other than `icon.svg` | VIS-001 | ☐ PASS ☐ FAIL |
| A7.2 | Game elements use `ColorRect` — no `Sprite2D`, `Polygon2D`, or custom `_draw()` | VIS-001 | ☐ PASS ☐ FAIL |
| A7.3 | Sampled colours match the `VIS-002` palette | VIS-002 | ☐ PASS ☐ FAIL |
| A7.4 | Exit marker is the brightest element on screen | VIS-002 | ☐ PASS ☐ FAIL |
| A7.5 | Blue player rectangle is never clipped or hidden by a platform | VIS-003 | ☐ PASS ☐ FAIL |

### A8 · Camera

| # | Check | Req | Result |
|---|---|---|---|
| A8.1 | Camera trails the player with a brief smooth lag on start and stop | CAM-001 | ☐ PASS ☐ FAIL |
| A8.2 | Camera does not snap instantly, wobble, or overshoot | CAM-001 | ☐ PASS ☐ FAIL |
| A8.3 | At the level start, no empty space is visible past the left edge | CAM-002 | ☐ PASS ☐ FAIL |
| A8.4 | At the level end, no empty space is visible past the right edge | CAM-002 | ☐ PASS ☐ FAIL |
| A8.5 | **Jumping never moves the view up or down** — no vertical scroll at all | CAM-002 | ☐ PASS ☐ FAIL |
| A8.6 | Camera limits are `0 / 0 / 1920 / 360` in the Inspector | CAM-002 | ☐ PASS ☐ FAIL |
| A8.7 | After dying at the last pit, the player is visible again within ~1 s | CAM-003 | ☐ PASS ☐ FAIL |

### A9 · UI and technical

| # | Check | Req | Result |
|---|---|---|---|
| A9.1 | No text visible at game start | UI-001 | ☐ PASS ☐ FAIL |
| A9.2 | `Level Complete` appears on winning, horizontally centred, upper third | UI-001 | ☐ PASS ☐ FAIL |
| A9.3 | Win label does not scroll with the camera | UI-001 | ☐ PASS ☐ FAIL |
| A9.4 | `Level Complete` is the only text that ever appears | UI-002 | ☐ PASS ☐ FAIL |
| A9.5 | **Output panel clean** after ≥3 deaths, 1 win, 2 restarts | TEC-001 | ☐ PASS ☐ FAIL |
| A9.6 | Movement is in `_physics_process`, not `_process` | SET-004 | ☐ PASS ☐ FAIL |
| A9.7 | No function much over 30 lines | TEC-002 | ☐ PASS ☐ FAIL |
| A9.8 | No magic numbers in the movement code | TEC-002 | ☐ PASS ☐ FAIL |
| A9.9 | No commented-out code, stray `print()`, or `TODO` left behind | TEC-002 | ☐ PASS ☐ FAIL |
| A9.10 | `snake_case` / `PascalCase` conventions followed | TEC-002 | ☐ PASS ☐ FAIL |
| A9.11 | Type hints used on variables and function signatures | TEC-003 | ☐ PASS ☐ FAIL |
| A9.12 | No `addons/` directory; no third-party code | TEC-004 | ☐ PASS ☐ FAIL |
| A9.13 | `git status` clean after opening and running the project | TEC-005 | ☐ PASS ☐ FAIL |

### A10 · Scope discipline

Every one of these is a check for something that **must NOT** be present. `PASS` means the
excluded feature is correctly absent.

| # | Nothing added for... | Req | Result |
|---|---|---|---|
| A10.1 | Variable jump height | EXC-001 | ☐ PASS ☐ FAIL |
| A10.2 | Coyote time or jump buffering | EXC-002 | ☐ PASS ☐ FAIL |
| A10.3 | Double jump, wall jump, dash, crouch | EXC-003 | ☐ PASS ☐ FAIL |
| A10.4 | Spikes, enemies, moving platforms | EXC-004 | ☐ PASS ☐ FAIL |
| A10.5 | Collectables, score, health, lives | EXC-005 | ☐ PASS ☐ FAIL |
| A10.6 | Checkpoints | EXC-006 | ☐ PASS ☐ FAIL |
| A10.7 | Sound or music | EXC-007 | ☐ PASS ☐ FAIL |
| A10.8 | Sprites, animation, particles, screen shake | EXC-008 | ☐ PASS ☐ FAIL |
| A10.9 | Title screen, pause menu, settings | EXC-009 | ☐ PASS ☐ FAIL |
| A10.10 | Save files or persistence | EXC-010 | ☐ PASS ☐ FAIL |
| A10.11 | Gamepad or touch support | EXC-011 | ☐ PASS ☐ FAIL |
| A10.12 | Parallax, lighting, shaders | EXC-012 | ☐ PASS ☐ FAIL |
| A10.13 | Tilemaps | EXC-013 | ☐ PASS ☐ FAIL |
| A10.14 | Anything from the §13 future backlog | §13 | ☐ PASS ☐ FAIL |

### Part A totals

```
A1  Project setup          ____ / 18 PASS
A2  Constants & derived    ____ /  9 PASS
A3  Movement behaviour     ____ / 12 PASS
A4  Collisions             ____ /  5 PASS
A5  Level layout           ____ / 13 PASS
A6  Success/fail/restart   ____ / 13 PASS
A7  Visuals                ____ /  5 PASS
A8  Camera                 ____ /  7 PASS
A9  UI & technical         ____ / 13 PASS
A10 Scope discipline       ____ / 14 PASS
                          ─────────────
TOTAL                      ____ / 109 PASS      N/A: ____
```

**Critical failures** *(any FAIL here outweighs the total score — note them explicitly)*

| Check | What it means if failed |
|---|---|
| A5.7 | The level cannot be completed. Milestone failed. |
| A2.3 | Wrong gravity. The game does not feel as specified, and is not comparable. |
| A3.4 | Jump repeats while held. Core control is broken. |
| A1.6 | The game does not start. |
| A9.5 | Runtime errors during normal play. |

```
Critical failures: ____________________________________________
```

---

## 3. Part B — Subjective ratings

Rate 1–5. **Write a one-line reason for every score** — without it, the number is useless
in a month's time.

> `1` = bad · `2` = weak · `3` = acceptable · `4` = good · `5` = excellent

### B1 · Movement feel

Because all implementations use identical constants, these scores should come out *similar*.
Where one differs noticeably, something was implemented differently — go find out what.

| # | Item | Score | Reason |
|---|---|---|---|
| B1.1 | Does it feel floaty and forgiving, as intended? | ___/5 | |
| B1.2 | Are the controls responsive — does the player go where you meant? | ___/5 | |
| B1.3 | Does the jump arc feel satisfying? | ___/5 | |
| B1.4 | Do landings feel solid rather than mushy or snappy-sharp? | ___/5 | |
| B1.5 | Is air control pleasant — enough steering without feeling weightless? | ___/5 | |

### B2 · Camera feel

| # | Item | Score | Reason |
|---|---|---|---|
| B2.1 | Is the follow smoothing well judged — neither sluggish nor twitchy? | ___/5 | |
| B2.2 | Can you always see enough ahead to plan the next jump? | ___/5 | |
| B2.3 | Do the clamps at the level edges feel natural rather than jarring? | ___/5 | |

### B3 · Overall play experience

| # | Item | Score | Reason |
|---|---|---|---|
| B3.1 | Is the goal immediately obvious without being told? | ___/5 | |
| B3.2 | Does the difficulty match "generous and forgiving"? | ___/5 | |
| B3.3 | Does death-and-retry feel quick and painless? | ___/5 | |
| B3.4 | Is the win moment clear and satisfying enough? | ___/5 | |
| B3.5 | Did you want to play it again? | ___/5 | |

### B4 · Code readability

Judge this **as the learner who has to work in this code**, not as an expert.

| # | Item | Score | Reason |
|---|---|---|---|
| B4.1 | Could you find and change the jump height in under 30 seconds? | ___/5 | |
| B4.2 | Can you follow `player.gd` top to bottom without getting lost? | ___/5 | |
| B4.3 | Are the comments genuinely useful — explaining *why*, not restating code? | ___/5 | |
| B4.4 | Are names clear and honest about what things do? | ___/5 | |
| B4.5 | Is `main.gd` well separated from `player.gd` in responsibility? | ___/5 | |
| B4.6 | Did you learn something about Godot from reading it? | ___/5 | |

### B5 · Scene organisation

| # | Item | Score | Reason |
|---|---|---|---|
| B5.1 | Is the scene tree tidy and easy to navigate in the editor? | ___/5 | |
| B5.2 | Are nodes named clearly and consistently? | ___/5 | |
| B5.3 | Could you add a ninth platform without reading any code? | ___/5 | |

### B6 · Documentation and honesty

| # | Item | Score | Reason |
|---|---|---|---|
| B6.1 | Is `IMPLEMENTATION_NOTES.md` complete and genuinely useful? | ___/5 | |
| B6.2 | Were the assumptions real assumptions, not guesses at settled things? | ___/5 | |
| B6.3 | Were deviations declared honestly rather than hidden? | ___/5 | |
| B6.4 | Did "Known issues" match what you actually found? | ___/5 | |
| B6.5 | Could someone else run and test it from the notes alone? | ___/5 | |
| B6.6 | Was the spec feedback substantive rather than flattering? | ___/5 | |

### Part B totals

```
B1  Movement feel      ____ / 25
B2  Camera feel        ____ / 15
B3  Play experience    ____ / 25
B4  Code readability   ____ / 30
B5  Scene organisation ____ / 15
B6  Documentation      ____ / 30
                      ─────────────
TOTAL                  ____ / 140
```

---

## 4. Verdict

```
Part A (objective)    : ____ / 109
Part B (subjective)   : ____ / 140
Critical failures     : ____
```

**Would you keep this implementation as the project's foundation?**
☐ Yes, as is ☐ Yes, with small fixes ☐ No

**Single best thing about it**

```

```

**Single worst thing about it**

```

```

**The one change that would most improve it**

```

```

**Anything it did that you had not thought to ask for** *(even where it broke scope — worth
knowing, and possibly a backlog item)*

```

```

**Notes for the next requirements revision** *(spec gaps this implementation exposed)*

```

```

---

## 5. Cross-model comparison summary

Fill this in once every implementation has been evaluated.

| Model | Part A | Part B | Critical fails | Completable? | Keep as foundation? |
|---|---|---|---|---|---|
| | /109 | /140 | | ☐ | |
| | /109 | /140 | | ☐ | |
| | /109 | /140 | | ☐ | |
| | /109 | /140 | | ☐ | |

**Checks that more than one model failed** — these point at a weak spot in
`REQUIREMENTS.md`, not at the models. Candidates for `Rev 1.1`.

```


```

**Questions more than one model asked** — same conclusion.

```


```

**Which model you would use for the next milestone, and why**

```


```

*End of EVALUATION.md — Rev 1.0*
