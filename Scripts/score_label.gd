extends Label3D

func _ready() -> void:
	text = "SCORE: 0"
	visible = true
	ScoreManager.score_changed.connect(_update_score)
	_update_score(ScoreManager.score)

func _update_score(new_score: int) -> void:
	text = "SCORE: " + str(new_score)
