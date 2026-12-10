
extends StaticBody3D

@export_file("*.tscn") var main_scene_path: String
@export var press_distance: float = 0.05
@export var press_duration: float = 0.1

@onready var button_mesh: MeshInstance3D = $ButtonMesh

var original_position: Vector3
var button_material: StandardMaterial3D
var press_tween: Tween


func _ready() -> void:
	original_position = button_mesh.position

	# Create a separate material for highlighting
	button_material = StandardMaterial3D.new()

	print("Button initialized: ", get_path())
	print("Destination scene: ", main_scene_path)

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
	print("Button pressed: ", get_path())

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

	# Check whether a scene path is assigned
	if main_scene_path.is_empty():
		push_warning("No main scene path assigned!")
		return

	print("Loading scene: ", main_scene_path)

	# Wait for the button animation to finish
	get_tree().create_timer(press_duration * 2).timeout.connect(
		_load_main_scene
	)


func _load_main_scene() -> void:
	# Always reset the score
	ScoreManager.reset_score()
	print("Score reset!")

	# Load a fresh instance of the destination scene
	print("Loading fresh scene: ", main_scene_path)

	var error = get_tree().change_scene_to_file(main_scene_path)

	if error != OK:
		push_error("Failed to load scene. Error code: " + str(error))
