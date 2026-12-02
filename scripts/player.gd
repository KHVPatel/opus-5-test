class_name Player
extends CharacterBody2D

## The player character for Milestone 1.
##
## Deliberately minimal: run left/right, and one single fixed-height jump.
## There is no variable jump height, no coyote time, no jump buffering and no
## double jump. Those are all listed as out of scope in REQUIREMENTS.md
## (EXC-001 to EXC-003) and must not be added here.


# ---------------------------------------------------------------------------
# Movement constants (REQUIREMENTS.md MOV-001)
#
# These eight values are mandatory and exact. Every implementation of the spec
# uses the same numbers so that all of them feel identical to play. They are
# gathered here so there is exactly one place to look for a tunable number.
# ---------------------------------------------------------------------------

## Maximum horizontal speed, in pixels per second.
const RUN_SPEED: float = 160.0

## Horizontal acceleration while standing on a floor.
const ACCELERATION: float = 800.0

## Horizontal deceleration while on a floor with no direction held. Matching
## ACCELERATION means stopping takes as long as starting, which reads as a
## short deliberate slide rather than an instant halt.
const FRICTION: float = 800.0

## Horizontal acceleration while airborne. Lower than ACCELERATION, so the
## player has less authority to change their mind mid-jump.
const AIR_ACCELERATION: float = 500.0

## Horizontal deceleration while airborne with no direction held. Deliberately
## very low: this is what lets a jump carry its momentum, and is most of what
## makes the movement feel floaty.
const AIR_FRICTION: float = 200.0

## Downward acceleration.
##
## Set explicitly rather than read from the project's default_gravity setting,
## which Godot ships as 980. At 980 the whole game would be roughly 50% less
## floaty than the agreed feel, so do not replace this with get_gravity().
const GRAVITY: float = 650.0

## Vertical velocity applied the instant a jump starts. Negative is upward,
## because Godot's Y axis points down.
##
## Together with GRAVITY this gives a 69 px jump, 0.46 s to the apex, and
## 0.92 s of total airtime.
const JUMP_VELOCITY: float = -300.0

## Terminal downward velocity, so that a long fall into a pit stops speeding
## up and stays readable.
const MAX_FALL_SPEED: float = 500.0


func _physics_process(delta: float) -> void:
	# Order matters. Gravity runs first, then the jump, so that a jump assigns
	# its exact velocity instead of inheriting this frame's gravity.
	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal_movement(delta)
	move_and_slide()


## Accelerates the player downward, up to the terminal velocity.
func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		return
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)


## Starts a jump if one was requested this frame and the player is grounded.
func _handle_jump() -> void:
	# is_action_just_pressed, never is_action_pressed: a jump needs a fresh key
	# press. With is_action_pressed, holding the key would re-trigger the jump
	# the moment the player landed and bounce them forever (MOV-004).
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY


## Accelerates toward the held direction, or decelerates toward a stop.
func _handle_horizontal_movement(delta: float) -> void:
	# get_axis returns -1, 0 or +1. Holding both directions cancels out to 0,
	# which falls through to the deceleration branch below (MOV-003).
	var direction: float = Input.get_axis("move_left", "move_right")
	var grounded: bool = is_on_floor()

	if is_zero_approx(direction):
		var deceleration: float = FRICTION if grounded else AIR_FRICTION
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
	else:
		var acceleration: float = ACCELERATION if grounded else AIR_ACCELERATION
		velocity.x = move_toward(velocity.x, direction * RUN_SPEED, acceleration * delta)


## Teleports the player back to a spawn point, fully stopped.
##
## Velocity has to be cleared as well as position: without that, the downward
## speed built up while falling into the pit would carry over and the player
## would drop straight through the starting platform (DTH-002).
func respawn_at(spawn_position: Vector2) -> void:
	position = spawn_position
	velocity = Vector2.ZERO


## Stops the player permanently, for use when the level has been won.
##
## Halting _physics_process is what guarantees the player cannot wander off the
## final platform and die after already winning (WIN-002). Nothing un-freezes
## them: restarting reloads the whole scene and builds a fresh player.
func freeze_for_win() -> void:
	velocity = Vector2.ZERO
	set_physics_process(false)
