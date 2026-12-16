extends Node3D

@onready var score_label: Label3D = $WorldEnvironment/ScoreLabel

const SAVE_PATH = "user://high_scores.txt"
const MAX_SCORES = 5

var high_scores: Array[int] = []


func _ready() -> void:
	load_scores()
	save_score()
	display_scores()
	
	var xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR initialized successfully!")
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		
		# TARGET YOUR SPECIFIC SUBVIEWPORT NODE HERE:
		$WorldEnvironment/SubViewport.use_xr = true
	else:
		print("OpenXR initialization FAILED.")



func load_scores() -> void:
	high_scores.clear()

	# Create a default leaderboard if no save exists
	if not FileAccess.file_exists(SAVE_PATH):
		high_scores = [0, 0, 0, 0, 0]
		write_scores()
		return

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		push_error("Could not open high score file.")
		high_scores = [0, 0, 0, 0, 0]
		return

	# Read saved scores
	while file.get_position() < file.get_length():
		var line = file.get_line()

		if line.is_valid_int():
			high_scores.append(int(line))

	file.close()

	# Sort highest to lowest
	high_scores.sort()
	high_scores.reverse()

	# Fill missing positions with zeros
	while high_scores.size() < MAX_SCORES:
		high_scores.append(0)

	# Keep only the top five
	if high_scores.size() > MAX_SCORES:
		high_scores.resize(MAX_SCORES)

	# Ensure the file contains the cleaned leaderboard
	write_scores()


func save_score() -> void:
	# Get the player's current score
	var current_score: int = ScoreManager.score

	# Add the new score
	high_scores.append(current_score)

	# Sort from highest to lowest
	high_scores.sort()
	high_scores.reverse()

	# Keep only the top five
	if high_scores.size() > MAX_SCORES:
		high_scores.resize(MAX_SCORES)

	# Save the updated leaderboard
	write_scores()


func write_scores() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file == null:
		push_error("Could not save high scores.")
		return

	for score in high_scores:
		file.store_line(str(score))

	file.close()



func display_scores() -> void:
	var current_score: int = ScoreManager.score

	var output = "YOUR SCORE: %d\n\n" % current_score
	output += "TOP 5 SCORES\n"

	for i in range(MAX_SCORES):
		output += "%d. %d" % [i + 1, high_scores[i]]

		# Add a marker next to the player's score
		if high_scores[i] == current_score and current_score > 0:
			output += "  <-- YOU"

		output += "\n"

	score_label.text = output
