# BUILD_PROMPT — Milestone 1

**For:** the human running the comparison
**Pairs with:** `REQUIREMENTS.md` Rev 1.0
**Revision:** `Rev 1.0`

---

## How to use this file

1. Check out a fresh implementation branch from the tagged baseline:
   ```bash
   git checkout -b impl/<model-name> baseline-rev1.0
   ```
2. Give the coding model **everything between the two `=====` markers below**, verbatim,
   together with the full text of `REQUIREMENTS.md`.
3. Change nothing else. Do not add hints, corrections, encouragement, or follow-up design
   guidance — any extra help you give one model and not another invalidates the comparison.
4. If the model asks a clarifying question, answer **only** from what `REQUIREMENTS.md`
   already says. If the answer genuinely is not in the document, tell the model to proceed
   using its own judgement and to record the assumption in `IMPLEMENTATION_NOTES.md`. Then
   log the question in your own notes — it means the spec has a gap worth fixing in
   `Rev 1.1`.
5. When the model finishes, commit its work on its own branch and run the full
   `EVALUATION.md` checklist.

> **The one rule that matters most:** every model gets the same prompt, the same
> requirements, and the same empty starter project. Differences in the results should come
> from the models, not from how you briefed them.

---

=====

# TASK

You are implementing **Milestone 1** of a 2D platformer in **Godot 4.7** using **GDScript**.

The complete specification is in the accompanying `REQUIREMENTS.md` (Rev 1.0). Read it
fully before writing any code. It is self-contained — it is the single source of truth, and
it deliberately prescribes exact numbers, exact coordinates, exact node types, and exact
file paths.

Your starting point is an empty Godot 4.7 project containing only `project.godot`,
`icon.svg`, and the project's documentation files. There is no existing gameplay code.

## What to build

Implement every requirement marked **Must** in `REQUIREMENTS.md`. Then implement the
requirements marked **Should**. Implement **Could** requirements only if everything else is
complete and working.

The deliverable is a Godot project that runs when you press F5 and presents a complete,
playable, winnable level.

## Hard rules

These exist so that several independent implementations of this specification can be
compared fairly. Deviating from them makes your work non-comparable, which is worse than
building something slightly less elegant.

1. **Use the exact numeric values given.** The eight movement constants in `MOV-001` and
   every coordinate in §5 are mandatory and exact. Do not retune them because you think
   different values would feel better. If you believe a value is wrong, implement the
   specified value anyway and write your objection in `IMPLEMENTATION_NOTES.md`.

2. **Use the exact names given.** File paths (`SET-006`), node names (`LVL-001`,
   `LVL-004`, `LVL-005`, `UI-001`), input action names (`SET-005`), and constant names
   (`MOV-001`) are all part of the specification.

3. **Use the specified node types** (`SET-007`). In particular the player is a
   `CharacterBody2D` moved with `move_and_slide()`, and platforms are `StaticBody2D` —
   not a `TileMap`/`TileMapLayer`.

4. **Set gravity explicitly to 650.0.** Do not read Godot's project-default gravity, which
   is 980 and would make the game far less floaty than specified.

5. **Do not add features.** Section 12 of `REQUIREMENTS.md` lists what is excluded, and
   section 13 lists a future backlog. Implementing anything from either list counts
   against you, even if the result is objectively nicer. Scope discipline is part of what
   is being evaluated. Notably: **no** variable jump height, **no** coyote time, **no**
   jump buffering, **no** double jump, **no** sound, **no** sprites, **no** menus.

6. **Build the scenes as real `.tscn` scene files**, authored so they are editable in the
   Godot editor. Do not generate the level procedurally from code at runtime, and do not
   create nodes in `_ready()` that the specification places in a scene.

7. **No external dependencies.** No addons, plugins, asset-library imports, or network
   access (`TEC-004`).

8. **Leave the console clean.** No errors or warnings in Godot's Output or Debugger panels
   during normal play (`TEC-001`).

## Code quality expectations

The person who will read this code is **learning to program**, and a second developer will
work in it too. Optimise for being understood.

- Group the eight movement constants at the top of `scripts/player.gd` under a clear
  heading, so every tunable number lives in one findable place.
- Keep functions short and single-purpose — nothing much over 30 lines.
- Use GDScript type hints on variables and function signatures (`TEC-003`).
- Comment the **why**, not the what. `# Air friction is low so jumps keep their momentum —
  this is the "floaty" feel` is useful. `# add gravity` is noise.
- Use `snake_case` for variables and functions, `PascalCase` for node names.
- No magic numbers in movement code — reference the named constants.
- Leave no commented-out code, no `print()` debugging, and no `TODO` markers behind.

## Also produce: `IMPLEMENTATION_NOTES.md`

Create this file at the project root. It is part of the deliverable and will be read during
evaluation. Use exactly these six headings.

```markdown
# Implementation Notes

**Model:** <your model name and version>
**Requirements revision:** Rev 1.0
**Date:** <YYYY-MM-DD>

## Summary
What you built, in 3–6 sentences. Mention anything structurally notable about how you
organised it.

## Assumptions
Every decision you had to make that REQUIREMENTS.md did not settle, and what you chose.
Be exhaustive — a short list here is a strong signal either that the spec was complete or
that you quietly guessed. If you made no assumptions, say so explicitly.

## Deviations
Anything you did differently from the specification, and why. Write "None." if there are
none. Do not hide deviations; an honestly declared deviation is far better than one found
during testing.

## How to run
Exact steps from a fresh clone to a playing game, including the Godot version, and the
controls. Assume the reader has never opened this project.

## How to test
How to verify the implementation works, organised so a human can follow it in order.
Include how to check the things that are hard to see — for example, how to confirm jump
height is 69 px, or how to confirm the camera is clamped at the level edges. Name the
Godot editor features you would use (such as Debug → Visible Collision Shapes).

## Known issues
Anything incomplete, fragile, untested, or that you are unsure about. Write "None known."
only if you genuinely believe it. Honesty here is scored positively; an empty section that
turns out to be wrong is scored negatively.
```

## Definition of done

Before you declare the work finished, confirm all of the following yourself:

- [ ] The project opens in Godot 4.7 with no import errors.
- [ ] Pressing F5 starts the level directly, with no menu.
- [ ] The player spawns standing still on the leftmost ground platform.
- [ ] `A`/`D`/arrows move the player; `Space`/`W`/`Up` jumps; `R` restarts.
- [ ] Holding the jump key continuously produces exactly one jump, not repeated bouncing.
- [ ] All seven gaps in the level can be jumped. **Play the level from start to finish and
      actually reach the exit.** An unwinnable level is a total failure of the milestone.
- [ ] Falling into any pit respawns the player instantly at the start, stationary.
- [ ] Touching the gold exit marker shows `Level Complete`.
- [ ] Pressing `R` after winning clears the message and makes the level playable again.
- [ ] The camera scrolls horizontally only, never vertically, and never shows empty space
      past the level's left or right edge.
- [ ] Running into the far left and far right ends of the level stops the player rather
      than dropping them into a void.
- [ ] No errors or warnings in the Output panel after a session with several deaths, one
      win, and two restarts.
- [ ] `IMPLEMENTATION_NOTES.md` exists and all six sections are filled in.
- [ ] Nothing from section 12 (exclusions) or section 13 (backlog) of `REQUIREMENTS.md` has
      been implemented.

## Finally

Report back with:

1. A short summary of what you built.
2. The list of files you created or modified.
3. Anything in the specification you found ambiguous, contradictory, or wrong — this is
   genuinely useful feedback, so do not soften it.
4. Your honest assessment of what in your implementation is weakest.

=====

---

## Notes for the human (not part of the prompt)

**Why the prompt is this prescriptive.** With exact numbers and exact coordinates fixed,
every implementation should play identically. What then varies is code structure,
readability, correctness, how faithfully the spec was followed, scope discipline, and the
honesty and usefulness of `IMPLEMENTATION_NOTES.md`. That is a much sharper signal than
"which of these five differently-tuned platformers do I like most".

**Things to watch for while evaluating.** In rough order of how often they are likely to
trip an implementation up:

| Watch for | Why it happens |
|---|---|
| Gravity of 980 instead of 650 | Reading `ProjectSettings` default gravity is the common Godot idiom, and almost every tutorial does it |
| Repeated bouncing when the jump key is held | `Input.is_action_pressed` used where `is_action_just_pressed` is needed |
| Rectangles offset by half their size | `RectangleShape2D` is centre-positioned; the spec's tables are top-left. Check with Debug → Visible Collision Shapes |
| Variable jump height sneaking in | It is such a standard platformer idiom that models add it reflexively, even though `EXC-001` forbids it |
| Coyote time sneaking in | Same reason (`EXC-002`) |
| Camera scrolling vertically | Camera limits not set, or set to the wrong values |
| Player built as a `RigidBody2D` | A real alternative approach, but it changes the feel entirely |
| Platforms built as a `TileMapLayer` | Also a real alternative, but it makes the levels non-comparable |
| `_process` used instead of `_physics_process` | Makes movement frame-rate dependent, which silently breaks the exact numbers |
| Respawn keeping the fall velocity | Position reset without resetting `velocity` |
| Win state re-triggering | `body_entered` firing more than once, or no guard flag |

**If a model asks you to change a requirement.** Do not change it mid-comparison. Note the
request, finish the round, and consider it for `Rev 1.1`. If you do issue `Rev 1.1`, every
model must be re-run against it.

*End of BUILD_PROMPT.md — Rev 1.0*
