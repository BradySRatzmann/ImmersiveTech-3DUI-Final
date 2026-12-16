
extends Node3D

@onready var music_player: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	music_player.play()
	music_player.finished.connect(_on_music_finished)


func _on_music_finished() -> void:
	music_player.play()
