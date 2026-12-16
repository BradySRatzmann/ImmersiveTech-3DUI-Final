
class_name BubblePointer_right
extends Node3D

@export var max_bubble_radius: float = 0.25
@export var throw_history_duration: float = 1.0

@onready var shape_cast: ShapeCast3D = $ShapeCast3D
@onready var bubble_mesh: MeshInstance3D = $BubbleMesh

var current_target: Node3D = null
var held_object: Node3D = null

# Velocity tracking
var previous_pointer_position: Vector3
var pointer_velocity: Vector3 = Vector3.ZERO

var velocity_history: Array[Vector3] = []
var velocity_timestamps: Array[float] = []
var history_clock: float = 0.0


func _ready() -> void:
	previous_pointer_position = global_position

	var sphere = SphereShape3D.new()
	sphere.radius = max_bubble_radius
	shape_cast.shape = sphere
	shape_cast.enabled = true

	if bubble_mesh:
		bubble_mesh.scale = Vector3.ONE * (max_bubble_radius * 2.0)


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return

	# Calculate controller velocity
	history_clock += delta

	pointer_velocity = (
		global_position - previous_pointer_position
	) / delta

	previous_pointer_position = global_position

	# Check whether the held object still exists
	if held_object != null and not is_instance_valid(held_object):
		held_object = null
		velocity_history.clear()
		velocity_timestamps.clear()

	# Keep held object attached to pointer
	if held_object:
		held_object.global_transform = global_transform

		# Record velocity while holding
		velocity_history.append(pointer_velocity)
		velocity_timestamps.append(history_clock)

		# Remove samples older than the history duration
		while velocity_timestamps.size() > 0:
			if history_clock - velocity_timestamps[0] > throw_history_duration:
				velocity_timestamps.pop_front()
				velocity_history.pop_front()
			else:
				break

		return

	# Clear target when bubble is hidden
	if not bubble_mesh.visible:
		_unfocus_target(current_target)
		current_target = null
		return

	shape_cast.force_shapecast_update()

	var closest_node: Node3D = null
	var min_distance: float = INF
	var bubble_center = global_position

	if shape_cast.is_colliding():
		for i in range(shape_cast.get_collision_count()):
			var collider = shape_cast.get_collider(i)

			if collider is Node3D:
				var interactable = _find_interactable(collider)

				if interactable == null:
					continue

				var dist = bubble_center.distance_to(
					interactable.global_position
				)

				if dist < min_distance:
					min_distance = dist
					closest_node = interactable

	if closest_node != current_target:
		_unfocus_target(current_target)
		current_target = closest_node
		_focus_target(current_target)


# Find the actual interactable object, including parent nodes
func _find_interactable(collider: Node) -> Node3D:
	var candidate = collider

	while candidate != null and candidate != self:
		if candidate is Node3D:
			if candidate.is_in_group("interactable_buttons") \
			or candidate.has_method("pick_up") \
			or candidate.has_method("press"):
				return candidate as Node3D

		candidate = candidate.get_parent()

	return null


# Right controller trigger pressed
func _on_xr_controller_3d_right_button_pressed(action_name: String) -> void:

	if action_name == "trigger_click" and bubble_mesh.visible:
		if current_target != null and is_instance_valid(current_target) and not held_object:

			# Activate buttons instead of picking them up
			if current_target.is_in_group("interactable_buttons"):
				if current_target.has_method("press"):
					current_target.press()
				return

			# Normal object pickup
			if not current_target.has_method("pick_up"):
				return

			held_object = current_target

			# Reset velocity history when picking up
			velocity_history.clear()
			velocity_timestamps.clear()
			history_clock = 0.0
			previous_pointer_position = global_position

			held_object.pick_up(self)

			_unfocus_target(held_object)
			current_target = null

	elif action_name == "ax_button":
		bubble_mesh.visible = not bubble_mesh.visible

		if not bubble_mesh.visible:
			_unfocus_target(current_target)
			current_target = null


# Right controller trigger released
func _on_xr_controller_3d_right_button_released(action_name: String) -> void:

	if action_name == "trigger_click":
		if held_object and is_instance_valid(held_object):

			# Calculate average velocity
			var average_velocity = Vector3.ZERO

			if velocity_history.size() > 0:
				for velocity in velocity_history:
					average_velocity += velocity

				average_velocity /= velocity_history.size()

			# Release object with average velocity
			if held_object.has_method("drop"):
				held_object.drop(average_velocity)

		held_object = null

		velocity_history.clear()
		velocity_timestamps.clear()


func _focus_target(target: Node3D) -> void:
	if target and is_instance_valid(target) and target.has_method("highlight"):
		target.highlight(true)


func _unfocus_target(target: Node3D) -> void:
	if target and is_instance_valid(target) and target.has_method("highlight"):
		target.highlight(false)
