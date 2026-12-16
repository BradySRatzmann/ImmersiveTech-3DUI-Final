extends Node3D

@export var environment_to_load: PackedScene

@export var num : int = 0

func _ready() -> void:
	var xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR initialized successfully!")
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		
		# TARGET YOUR SPECIFIC SUBVIEWPORT NODE HERE:
		$WorldEnvironment/SubViewport.use_xr = true
	else:
		print("OpenXR initialization FAILED.")
		
func _process(delta: float) -> void:
	if ScoreManager.score > num:
		await get_tree().create_timer(2.5).timeout
		ScoreManager.reset_score()
		if environment_to_load:
			get_tree().change_scene_to_packed(environment_to_load)
		else:
			push_warning("No environment scene assigned!")
