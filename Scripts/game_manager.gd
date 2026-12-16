
extends Node

@export var game_duration: float = 120.0
@export var summary_scene: PackedScene

var time_remaining: float = 0.0
var timer_active: bool = false


func _ready() -> void:
	start_timer()


func _process(delta: float) -> void:
	if not timer_active:
		return

	time_remaining -= delta

	if time_remaining <= 0.0:
		time_remaining = 0.0
		end_game()


func start_timer() -> void:
	time_remaining = game_duration
	timer_active = true


func end_game() -> void:
	timer_active = false

	if summary_scene:
		get_tree().change_scene_to_packed(summary_scene)
	else:
		push_error("No summary scene assigned!")
