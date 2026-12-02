extends Node2D
## The level: decides when the player wins, dies, or restarts.

var _won: bool = false

@onready var _player: Player = $Player
@onready var _win_label: Label = $UI/WinLabel


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		# Reloading the scene is the simplest way to guarantee a pristine start.
		get_tree().reload_current_scene()


func _on_exit_body_entered(_body: Node2D) -> void:
	if _won:
		return
	_won = true
	_win_label.visible = true
	# Disabling physics freezes the player, so nobody can die after winning.
	_player.set_physics_process(false)


func _on_kill_zone_body_entered(_body: Node2D) -> void:
	if _won:
		return
	_player.respawn()
