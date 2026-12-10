
extends RigidBody3D

@export var glow_color: Color = Color.CYAN
@export var emission_energy: float = 3.0
@export var alpha_transparency: float = 0.5

@export var throw_multiplier: float = 1.5

@export var despawn_height: float = -10.0

@export var gravity_multiplier: float = 0.3


@onready var visual_node: GeometryInstance3D = $CSGBox3D

var original_material: Material = null
var glow_material: StandardMaterial3D


func _ready() -> void:
	if visual_node:
		gravity_scale = gravity_multiplier

		# Generate a random color
		glow_color = Color(
			randf(),
			randf(),
			randf()
		)

		# Create the normal, fully opaque material
		var normal_material = StandardMaterial3D.new()
		normal_material.albedo_color = glow_color
		normal_material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED

		original_material = normal_material
		visual_node.material_override = original_material

		# Create the glowing highlight material
		glow_material = StandardMaterial3D.new()
		glow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

		var transparent_color = glow_color
		transparent_color.a = alpha_transparency
		glow_material.albedo_color = transparent_color

		glow_material.emission_enabled = true
		glow_material.emission = glow_color
		glow_material.emission_energy_multiplier = emission_energy


func _physics_process(_delta: float) -> void:
	if global_position.y < despawn_height:
		queue_free()


func highlight(enable: bool) -> void:
	if not visual_node:
		return

	if enable:
		visual_node.material_override = glow_material
	else:
		visual_node.material_override = original_material


func pick_up(_hand: Node3D) -> void:
	freeze = true


func drop(throw_velocity: Vector3) -> void:
	freeze = false
	linear_velocity = throw_velocity * throw_multiplier
	angular_velocity = Vector3.ZERO
