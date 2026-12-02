class_name Player
extends CharacterBody2D
## The player: runs left/right and makes one fixed-height jump.

# --- Movement constants: every tunable number lives here -------------------

const RUN_SPEED: float = 160.0  # Maximum horizontal speed, px/s
const ACCELERATION: float = 800.0  # Horizontal speed gain on the floor, px/s²
const FRICTION: float = 800.0  # Horizontal speed loss on the floor with no input, px/s²
const AIR_ACCELERATION: float = 500.0  # Horizontal speed gain in the air, px/s²
# Air friction is low so jumps keep their momentum - this is the "floaty" feel.
const AIR_FRICTION: float = 200.0  # Horizontal speed loss in the air with no input, px/s²
# Set explicitly: Godot's project default (980) would make jumps far less floaty.
const GRAVITY: float = 650.0  # Downward acceleration, px/s²
const JUMP_VELOCITY: float = -300.0  # Upward is negative in Godot's 2D space
const MAX_FALL_SPEED: float = 500.0  # Terminal velocity, px/s

# ---------------------------------------------------------------------------

# Remembered at startup so respawning needs no hard-coded coordinates.
var _spawn_position: Vector2

@onready var _camera: Camera2D = $Camera2D


func _ready() -> void:
	_spawn_position = position


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_try_jump()
	_apply_horizontal_movement(delta)
	move_and_slide()


## Puts the player back at the start, standing still.
func respawn() -> void:
	position = _spawn_position
	velocity = Vector2.ZERO
	# Without this the camera would slowly glide back from the far end of the level.
	_camera.reset_smoothing()


func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		return
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)


func _try_jump() -> void:
	# "just_pressed" demands a fresh press, so holding the key cannot bounce.
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY


func _apply_horizontal_movement(delta: float) -> void:
	# get_axis returns 0 when both keys are held, which gives the required "no input".
	var direction: float = Input.get_axis("move_left", "move_right")
	var on_floor: bool = is_on_floor()
	if direction != 0.0:
		var acceleration: float = ACCELERATION if on_floor else AIR_ACCELERATION
		velocity.x = move_toward(velocity.x, direction * RUN_SPEED, acceleration * delta)
	else:
		var friction: float = FRICTION if on_floor else AIR_FRICTION
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
