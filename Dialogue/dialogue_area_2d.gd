extends Area2D

const DialogueSystemPreload = preload("res://Dialogue/dialogue_system.tscn")
@onready var pointer: AnimatedSprite2D = %Pointer
@onready var naulit: CharacterBody2D = %Naulit

@export var activate_instant: bool
@export var only_activate_once: bool
@export var override_dialogue_position: bool
@export var override_position: Vector2
@export var dialogue: Array[DE]

var player_body_in: bool = true
var has_activated: bool = false
var desired_dialogue_pos: Vector2

var pointed = false

var player_node: CharacterBody2D = null

func _ready() -> void:
	for i in get_tree().get_nodes_in_group("Player"):
		player_node = i

func _process(_delta: float) -> void:
	if !Global.in_dialogue && !pointed:
		pointed = true
		pointer.visible = true
	
	if !player_node:
		for i in get_tree().get_nodes_in_group("Player"):
			player_node = i
		return
	
	if !activate_instant && player_body_in:
		if only_activate_once && has_activated:
			set_process(false)
			return
		
		if Input.is_action_just_pressed("Accept") && !Global.in_dialogue:
			_activate_dialogue()
			player_body_in = false

func _activate_dialogue() -> void:
	has_activated = true
	Global.in_dialogue = true
	
	var new_dialogue = DialogueSystemPreload.instantiate()
	if override_dialogue_position:
		desired_dialogue_pos = override_position
	new_dialogue.global_position = desired_dialogue_pos
	new_dialogue.dialogue = dialogue
	get_parent().add_child(new_dialogue)
	
	
	
func _on_body_entered(body: Node2D) -> void:
	if only_activate_once && has_activated:
		return
	if body.is_in_group("Player") && !naulit.started:
		if pointed:
			pointer.visible = true
		player_body_in = true
		if activate_instant:
			_activate_dialogue()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_body_in = false
		pointer.visible = false
