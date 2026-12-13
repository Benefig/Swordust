extends Node2D

@onready var button_fx = preload("res://SFX/Dialogue/Menu_Select.wav")

func _ready() -> void:
	AudioPlayer.play_music_level(1)

func _on_button_pressed() -> void:
	AudioPlayer.playFX(button_fx, -12.0)
	get_tree().call_deferred("change_scene_to_file", "res://map.tscn")
