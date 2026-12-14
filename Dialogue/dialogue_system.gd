extends Node2D

const DialogueButtonPreload = preload("res://Dialogue/dialogue_button.tscn")

@onready var speaker_sprite: Sprite2D = %SpeakerSprite
@onready var dialogue_label: RichTextLabel = %DialogueLabel
@onready var button_contaner: HBoxContainer = %button_contaner
@onready var speaker_parent: Control = %SpeakerParent
@onready var dialogue_sound: AudioStreamPlayer = %DialogueSound
@onready var speaker_name: Label = %SpeakerName
@onready var panel: AnimatedSprite2D = %Panel
@onready var h_box_container: HBoxContainer = %HBoxContainer

@onready var button_fx = preload("res://SFX/Dialogue/Menu_Select.wav")

var dialogue: Array[DE]
var current_dialogue_item: int = 0
var next_item: bool = true

var in_choice: bool = false
var ended: bool = false
var played: bool = false

var player_node: CharacterBody2D

func _ready() -> void:
	visible = false
	button_contaner.visible = true
	
	for i in get_tree().get_nodes_in_group("Player"):
		player_node = i

func _process(_delta: float) -> void:
	if current_dialogue_item == dialogue.size() && !ended:
		ended = true
		h_box_container.visible = false
		next_item = false
		panel.play_backwards("Open")
		await panel.animation_finished
		if !Global.in_cutscene:
			Global.in_dialogue = false
		queue_free()
		return
	
	if next_item && current_dialogue_item < dialogue.size():
		next_item = false
		var i = dialogue[current_dialogue_item]
		
		if i is DialogueFuction:
			if i.hide_dialogue_box:
				visible = false
			else:
				visible = true
			_function_resource(i)
		elif i is DialogueChoice:
			visible = true
			_choice_resource(i)
		elif i is DialogueText:
			visible = true
			_text_resource(i)
		else:
			print("Oppsie!")
			current_dialogue_item += 1
			next_item = true
	

func _function_resource(i: DialogueFuction) -> void:
	var target_node = get_node(i.target_path)
	if target_node.has_method(i.function_name):
		if i.function_arguments.size() == 0:
			target_node.call(i.function_name)
		else:
			target_node.callv(i.function_name, i.function_arguments)
	
	if i.wait_for_signal_to_continue:
		var signal_name = i.wait_for_signal_to_continue
		if target_node.has_signal(signal_name):
			var signal_state = { "done": false}
			var callable = func(_args): signal_state.done = true
			target_node.connect(signal_name, callable, CONNECT_ONE_SHOT)
			while not signal_state.done:
				await get_tree().process_frame
	
	if !in_choice:
		current_dialogue_item += 1
		next_item = true
 
func _choice_resource(i: DialogueChoice) -> void:
	in_choice = true
	#set speaker name
	dialogue_label.text = i.text
	dialogue_label.visible_characters = -1
	if i.speaker_img:
		speaker_parent.visible = true
		speaker_sprite.texture = i.speaker_img
		speaker_sprite.hframes = i.speaker_img_Hframes
		speaker_sprite.frame = min(i.speaker_img_select_frame, i.speaker_img_Hframes-1)
	else:
		speaker_parent.visible = false
	button_contaner.visible = true
	
	for item in i.choice_text.size():
		var DialogueButtonVar = DialogueButtonPreload.instantiate()
		DialogueButtonVar.text = i.choice_text[item]
		
		var function_resource: DialogueFuction = i.choice_function_call[item]
		if function_resource:
			DialogueButtonVar.connect("pressed", 
			Callable(get_node(function_resource.target_path), function_resource.function_name).bindv(function_resource.function_arguments),
			CONNECT_ONE_SHOT)
			if function_resource.hide_dialogue_box:
				DialogueButtonVar.connect("pressed", hide, CONNECT_ONE_SHOT)
		
			DialogueButtonVar.connect("pressed",
			_choice_button_pressed.bind(get_node(function_resource.target_path), function_resource.wait_for_signal_to_continue),
			CONNECT_ONE_SHOT)
		else:
			DialogueButtonVar.connect("pressed", _choice_button_pressed.bind(null, ""), CONNECT_ONE_SHOT)
		button_contaner.add_child(DialogueButtonVar)

func _choice_button_pressed(target_node: Node, wait_for_signal_to_continue: String):
	button_contaner.visible = false
	for i in button_contaner.get_children():
		i.queue_free()
	AudioPlayer.playFX(button_fx, -12.0)
	
	if wait_for_signal_to_continue:
		var signal_name = wait_for_signal_to_continue
		if target_node.has_signal(signal_name):
			var signal_state = { "done": false}
			var callable = func(_args): signal_state.done = true
			target_node.connect(signal_name, callable, CONNECT_ONE_SHOT)
			while not signal_state.done:
				await get_tree().process_frame
	in_choice = false
	current_dialogue_item += 1
	next_item = true
	
func _text_resource(i: DialogueText) -> void:
	await get_tree().process_frame
	
	speaker_name.text = i.speaker_name
	dialogue_sound.stream = i.text_sound
	dialogue_sound.volume_db = i.text_volume_db

	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera && i.camera_position != Vector2(999.999, 999.999):
		var camera_tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		camera_tween.tween_property(camera, "global_position", i.camera_position, i.camera_transition_time)

	if current_dialogue_item == 0:
		panel.play("Open")
		await panel.animation_finished
		h_box_container.visible = true

	if !i.speaker_img:
		speaker_parent.visible = false
	else:
		speaker_parent.visible = true
		speaker_sprite.texture = i.speaker_img
		speaker_sprite.hframes = i.speaker_img_Hframes
		speaker_sprite.frame = 0

	dialogue_label.visible_characters = 0
	dialogue_label.text = i.text

	var text_without_square_brackets: String = _text_without_square_brakets(i.text)
	var total_characters: int = text_without_square_brackets.length()
	var character_timer: float = 0.0
	var skipped: bool = false

	while dialogue_label.visible_characters < total_characters:
		if Input.is_action_just_pressed("Accept"):
			dialogue_label.visible_characters = total_characters
			skipped = true
			break

		character_timer += get_process_delta_time()

		if character_timer >= (1.0 / i.text_speed) or text_without_square_brackets[dialogue_label.visible_characters] == " ":
			var character: String = text_without_square_brackets[dialogue_label.visible_characters]
			dialogue_label.visible_characters += 1

			if character != " ":
				dialogue_sound.pitch_scale = randf_range(i.text_volume_pitch_min, i.text_volume_pitch_max)
				dialogue_sound.play()

				if i.speaker_img_Hframes != 1 && played == false:
					if speaker_sprite.frame < i.speaker_img_Hframes - 1:
						if speaker_sprite.frame == i.speaker_img_Hframes - 2 && i.one_shot:
							played = true
						else:
							speaker_sprite.frame += 1
					else:
						speaker_sprite.frame = 0

			character_timer = 0.0

		await get_tree().process_frame

	speaker_sprite.frame = min(i.speaker_img_rest_frame, i.speaker_img_Hframes - 1)

	if skipped:
		while Input.is_action_pressed("Accept"):
			await get_tree().process_frame

	while true:
		await get_tree().process_frame

		if Input.is_action_just_pressed("Accept"):
			current_dialogue_item += 1
			next_item = true
			return

func _text_without_square_brakets(text: String) -> String:
	var result: String = ""
	var inside_braket: bool = false
	
	for i in text:
		if i == "[":
			inside_braket = true
			continue
		if i == "]":
			inside_braket = false
			continue
		
		if !inside_braket:
			result += i
	
	return result
		
