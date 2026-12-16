
extends Label3D

@onready var GameManager = $"../../GameManager"


func _ready() -> void:
	text = ""


func _process(_delta: float) -> void:
	var total_seconds = roundi(GameManager.time_remaining)
	var minutes = total_seconds / 60
	var seconds = total_seconds % 60

	text = "Time Left: %02d:%02d" % [minutes, seconds]
