
extends StaticBody3D

@export var throwable_scene = load("res://Scenes/Interactables.tscn")
@export var press_distance: float = 0.05
@export var press_duration: float = 0.1

@onready var button_mesh: MeshInstance3D = $ButtonMesh
@onready var spawn_point: Node3D = $"../SpawnPoint"
@onready var spawn_audio: AudioStreamPlayer = $"../SpawnAudio"

var original_position: Vector3
var button_material: StandardMaterial3D
var press_tween: Tween


func _ready() -> void:
	original_position = button_mesh.position

	# Create a separate material for highlighting
	button_material = StandardMaterial3D.new()



func highlight(enabled: bool) -> void:
	if enabled:
		button_material.albedo_color = Color(1.0, 0.8, 0.2)
		button_material.emission_enabled = true
		button_material.emission = Color(1.0, 0.6, 0.1)

		button_mesh.material_override = button_material
	else:
		# Restore the original editor material
		button_mesh.material_override = null

func press() -> void:
	# Animate the button downward
	if press_tween and press_tween.is_running():
		press_tween.kill()

	press_tween = create_tween()

	press_tween.tween_property(
		button_mesh,
		"position",
		original_position + Vector3.DOWN * press_distance,
		press_duration
	)

	press_tween.tween_property(
		button_mesh,
		"position",
		original_position,
		press_duration
	)

	# Spawn a new throwable object
	if throwable_scene:
		var new_object = throwable_scene.instantiate() as Node3D

		if new_object:
			get_tree().current_scene.add_child(new_object)
			new_object.global_transform = spawn_point.global_transform

		else:
			push_warning("Throwable scene root must be a Node3D.")

	else:
		push_warning("No throwable scene assigned to the spawner!")

	# Play spawn sound
	if spawn_audio:
		spawn_audio.play()
