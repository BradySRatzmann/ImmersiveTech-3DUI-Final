extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position = position + Vector3(randf_range(-1,1),randf_range(-1,1),0)
