
extends Node3D

# Customizable planet settings
@export var mute_audio : bool = false
@export var rotation_speed: float = 1.0 # Radians per second
@export var points: int = 10
@export var gravity_radius: float = 15.0
@export var capture_radius: float = 3.0
@export var orbit_radius: float = 2.5
@export var orbit_speed: float = 1.5
@export var orbit_height: float = 0.0
@export var max_orbiting_objects: int = 10


# Planet orbit settings
enum OrbitMode {
	NONE,
	HORIZONTAL,
	VERTICAL,
	BOTH
}

@export_group("Planet Orbit")
@export var orbit_mode: OrbitMode = OrbitMode.NONE
@export var orbit_radius_from_player: float = 5.0
@export var horizontal_orbit_speed: float = 0.3
@export var vertical_orbit_speed: float = 0.2
@export var player_orbit_height: float = 0.0
@export var player_camera: Node3D

var orbit_angle: float = 0.0
var vertical_angle: float = 0.0


@onready var gravity_field: Area3D = $GravityField
@onready var orbiting_objects: Node3D = $OrbitingObjects


# Scoring audio
@onready var exe_audio: AudioStreamPlayer = $ExeAudio
@onready var great_audio: AudioStreamPlayer = $GreatAudio
@onready var nice_audio: AudioStreamPlayer = $NiceAudio

var orbit_data: Dictionary = {}


func _ready() -> void:
	
	update_planet_color()
	# Configure gravity field radius
	var gravity_shape = gravity_field.get_node("CollisionShape3D")
	gravity_shape.shape = gravity_shape.shape.duplicate()
	gravity_shape.shape.radius = gravity_radius

	# Connect gravity detection
	gravity_field.body_entered.connect(_on_gravity_body_entered)

	# Initialize planet orbit angles
	orbit_angle = randf_range(0.0, TAU)
	vertical_angle = 0.0



func _process(delta: float) -> void:
	# Don't orbit if disabled or no camera is assigned
	if orbit_mode == OrbitMode.NONE or player_camera == null:
		return

	# Update orbit angles
	if orbit_mode == OrbitMode.HORIZONTAL or orbit_mode == OrbitMode.BOTH:
		orbit_angle += horizontal_orbit_speed * delta

	if orbit_mode == OrbitMode.VERTICAL or orbit_mode == OrbitMode.BOTH:
		vertical_angle += vertical_orbit_speed * delta

	var orbit_offset = Vector3.ZERO

	if orbit_mode == OrbitMode.HORIZONTAL:
		# Horizontal circle (XZ plane)
		orbit_offset = Vector3(
			cos(orbit_angle),
			0.0,
			sin(orbit_angle)
		) * orbit_radius_from_player

	elif orbit_mode == OrbitMode.VERTICAL:
		# Vertical circle (YZ plane)
		orbit_offset = Vector3(
			0.0,
			cos(vertical_angle),
			sin(vertical_angle)
		) * orbit_radius_from_player

	elif orbit_mode == OrbitMode.BOTH:
		# Combined 3D orbit with a constant radius
		orbit_offset = Vector3(
			cos(orbit_angle) * cos(vertical_angle),
			sin(vertical_angle),
			sin(orbit_angle) * cos(vertical_angle)
		) * orbit_radius_from_player

	# Move planet around the player
	global_position = player_camera.global_position + orbit_offset + Vector3.UP * player_orbit_height


func _physics_process(delta: float) -> void:
	rotate_y(rotation_speed * delta)
	# Check objects inside the gravity field
	for body in gravity_field.get_overlapping_bodies():
		if not body is RigidBody3D:
			continue

		if orbit_data.has(body):
			continue

		# Don't allow another planet to claim this object
		if body.has_meta("owning_planet"):
			continue

		# Check distance from planet center
		var distance = global_position.distance_to(body.global_position)

		# Capture only inside the inner capture radius
		if distance <= capture_radius:

			# Make room if the planet is already full
			if orbit_data.size() >= max_orbiting_objects:
				_remove_oldest_object()

			# Assign ownership
			body.set_meta("owning_planet", get_instance_id())

			# Award points
			ScoreManager.add_score(points)

			# Play scoring audio
			if points >= 100 && not mute_audio:
				exe_audio.play()
			elif points >= 50 && not mute_audio:
				great_audio.play()
			elif points>=0 && not mute_audio:
				nice_audio.play()

			# Immediately start orbit
			_capture_object(body)

	# Update orbiting objects
	for body in orbit_data.keys():
		if not is_instance_valid(body):
			orbit_data.erase(body)
			continue

		var data = orbit_data[body]
		data["angle"] += orbit_speed * delta

		var angle = data["angle"]
		var radius = data["radius"]

		# Calculate position relative to planet
		var offset = Vector3(
			cos(angle) * radius,
			orbit_height,
			sin(angle) * radius
		)

		body.global_position = global_position + offset


func _on_gravity_body_entered(_body: Node3D) -> void:
	pass


func _capture_object(body: RigidBody3D) -> void:
	# Stop physics simulation
	body.freeze = true
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO

	# Reparent while preserving world position
	body.reparent(orbiting_objects, true)

	# Assign starting orbit angle
	var starting_angle = randf_range(0.0, TAU)

	orbit_data[body] = {
		"angle": starting_angle,
		"radius": orbit_radius
	}


func _remove_oldest_object() -> void:
	if orbit_data.is_empty():
		return

	# Get the oldest captured object
	var oldest_body = orbit_data.keys()[0]

	# Remove it from the orbit dictionary
	orbit_data.erase(oldest_body)

	# Remove its ownership metadata and delete it
	if is_instance_valid(oldest_body):
		oldest_body.remove_meta("owning_planet")
		oldest_body.queue_free()

	print("Removed oldest orbiting object to make room.")
	

func update_planet_color() -> void:
	var planet_name: String = ""

	if points < 20:
		planet_name = "Mercury"
	elif points < 30:
		planet_name = "Venus"
	elif points < 40:
		planet_name = "Earth"
	elif points < 50:
		planet_name = "Mars"
	elif points < 60:
		planet_name = "Jupiter"
	elif points < 70:
		planet_name = "Saturn"
	elif points < 100:
		planet_name = "Uranus"
	else:
		planet_name = "Neptune"

	var material_path = "res://Materials/" + planet_name + ".tres"

	var material = load(material_path) as Material

	if material:
		$PlanetMesh.material_override = material
	else:
		push_warning("Could not load planet material: " + material_path)
