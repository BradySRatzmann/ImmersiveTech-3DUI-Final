extends Node3D

@onready var right_cube = load("res://Scenes/Interactables.tscn")

@export var timer = 10

func _ready() -> void:
	while 1 == 1:
		var instance = right_cube.instantiate()
		add_child(instance)
		$"AudioStreamPlayer".play()
		await get_tree().create_timer(timer).timeout
