extends Node2D

## The level controller.
##
## Owns the three things that are about the level rather than about the player:
## winning, respawning after a fall, and the manual restart key.


@onready var _player: Player = $Player
@onready var _exit: Area2D = $Exit
@onready var _kill_zone: Area2D = $KillZone
@onready var _win_label: Label = $UI/WinLabel

## Where the player goes when they die.
##
## Read from wherever the Player node sits in main.tscn, rather than written out
## again as a coordinate here. That way moving the player in the editor moves
## the respawn point too, and there is no second copy to keep in sync.
@onready var _spawn_position: Vector2 = _player.position

## True once the exit has been touched. Guards the win from firing twice.
var _has_won: bool = false

## True once a restart has been requested, so that mashing the key cannot ask
## the scene tree to reload several times in the same frame.
var _is_restarting: bool = false


func _ready() -> void:
	# Connected here in code rather than in the editor so that everything this
	# script reacts to can be found by reading this one file.
	_exit.body_entered.connect(_on_exit_body_entered)
	_kill_zone.body_entered.connect(_on_kill_zone_body_entered)
	_win_label.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _is_restarting or not event.is_action_pressed("restart"):
		return
	_is_restarting = true
	get_tree().reload_current_scene()


## Wins the level when the player reaches the exit marker.
func _on_exit_body_entered(body: Node2D) -> void:
	if _has_won or body != _player:
		return
	_has_won = true
	_win_label.visible = true
	_player.freeze_for_win()


## Respawns the player when they fall past the bottom of the level.
func _on_kill_zone_body_entered(body: Node2D) -> void:
	# Ignore the kill zone once the level is won, so a won run can never be
	# turned into a death (WIN-002).
	if _has_won or body != _player:
		return
	_player.respawn_at(_spawn_position)
