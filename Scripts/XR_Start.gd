extends Node3D

func _ready() -> void:
	var xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR initialized successfully!")
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		
		# TARGET YOUR SPECIFIC SUBVIEWPORT NODE HERE:
		$WorldEnvironment/SubViewport.use_xr = true
	else:
		print("OpenXR initialization FAILED.")
