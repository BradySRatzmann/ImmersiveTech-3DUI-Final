
extends Label3D

const SAVE_PATH = "user://high_scores.txt"
const MAX_SCORES = 5

func _ready() -> void:
	display_high_scores()


func display_high_scores() -> void:
	var high_scores: Array[int] = []

	# Load saved scores
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)

		if file:
			while file.get_position() < file.get_length():
				var line = file.get_line()

				if line.is_valid_int():
					high_scores.append(int(line))

			file.close()

	# Sort highest to lowest
	high_scores.sort()
	high_scores.reverse()

	# Display leaderboard
	var output = "TOP 5 SCORES\n"

	for i in range(MAX_SCORES):
		if i < high_scores.size():
			output += "%d. %d\n" % [i + 1, high_scores[i]]
		else:
			output += "%d. ---\n" % [i + 1]

	text = output
