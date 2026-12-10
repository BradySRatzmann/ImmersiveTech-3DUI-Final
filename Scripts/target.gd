extends Area3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("drop"):
		var target = get_parent()
		$"AudioStreamPlayer".play()

		ScoreManager.add_score(target.points)

		print("Target hit! +", target.points, " points")

		body.queue_free()
