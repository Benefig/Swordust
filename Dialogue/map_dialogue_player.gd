extends Node2D

const DialogueSystemPreload = preload("res://Dialogue/dialogue_system.tscn")

@export var override_dialogue_position: bool
@export var override_position: Vector2
@export var dialogue: Array[DE]

var player_body_in: bool = false
var desired_dialogue_pos: Vector2

func _activate_dialogue() -> void:
	Global.in_dialogue = true
	var new_dialogue = DialogueSystemPreload.instantiate()
	if override_dialogue_position:
		desired_dialogue_pos = override_position
	new_dialogue.global_position = desired_dialogue_pos
	new_dialogue.dialogue = dialogue
	get_parent().add_child(new_dialogue)
