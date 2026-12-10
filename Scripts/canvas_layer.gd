
extends CanvasLayer

@onready var score_label: Label = $Label

func _ready() -> void:
	ScoreManager.score_changed.connect(_update_score)
	_update_score(ScoreManager.score)


func _update_score(new_score: int) -> void:
	score_label.text = "Score: " + str(new_score)
