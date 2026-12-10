
extends Node3D

enum OrbitMode {
	NONE,
	HORIZONTAL,
	VERTICAL,
	BOTH
}

@export var orbit_mode: OrbitMode = OrbitMode.HORIZONTAL

@export var horizontal_speed: float = 0.3
@export var vertical_speed: float = 0.2

@export var player_camera: Node3D


func _process(delta: float) -> void:

	# Keep the orbit centered on the player's head
	if player_camera:
		global_position = player_camera.global_position

	# Rotate planets horizontally
	if orbit_mode == OrbitMode.HORIZONTAL or orbit_mode == OrbitMode.BOTH:
		rotate_y(horizontal_speed * delta)

	# Rotate planets vertically
	if orbit_mode == OrbitMode.VERTICAL or orbit_mode == OrbitMode.BOTH:
		rotate_object_local(Vector3.RIGHT, vertical_speed * delta)
