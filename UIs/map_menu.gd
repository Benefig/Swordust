extends Control
@onready var bg: AnimatedSprite2D = %BG
@onready var step: AnimatedSprite2D = %Step
@onready var home: AnimatedSprite2D = %Home
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var highlight: Sprite2D = %Highlight
@onready var level_1: Button = %Level1
@onready var level_2: Button = %Level2
@onready var level_3: Button = %Level3
@onready var level_4: Button = %Level4
@onready var level_5: Button = %Level5
@onready var level_6: Button = %Level6
@onready var buttons: Node2D = %Buttons
@onready var pointer: AnimatedSprite2D = %Pointer

@onready var button_fx = preload("res://SFX/Dialogue/Menu_Select.wav")
@onready var open_fx = preload("res://SFX/Dialogue/Open.wav")

var button_list: Array[Button]

func _ready() -> void:
	for child in buttons.get_children():
		button_list.append(child)
	button_on()
	highlight.frame = 0
	pointer.play("Start")
	map_setup()
	animation_player.play("Show")
	AudioPlayer.playFX(open_fx, -6.0)

func end():
	bg.play("End")
	step.play("End")
	home.play("End")

func button_on():
	for i in range(Global.current_level):
		if i < 6:
			button_list[i].visible = true

func map_setup():
	home.stop()
	step.stop()
	bg.stop()
	match Global.current_level:
		1:
			home.play("Start")
			bg.play("Start")
			step.play("Start")
			pointer.play("One")
		2:
			home.play("One_End")
			bg.play("Two")
			step.animation = "Two"
			pointer.play("Two")
		3:
			home.play("Two_End")
			bg.play("Three")
			step.animation = "Three"
			pointer.play("Three")
		4:
			home.play("Three_End")
			bg.play("Four")
			step.animation = "Four"
			pointer.play("Four")
		5:
			home.play("Four_End")
			bg.play("Five")
			step.animation = "Five"
			pointer.play("Five")
		6:
			home.play("Five_End")
			bg.play("Five")
			step.animation = "Six"
			pointer.play("Six")
	
	if Global.phrase == Global.current_level:
		home.stop()
		step.stop()
		match Global.phrase:
			1:
				home.play("One")
			2:
				home.play("Two")
				step.animation = "Two"
				step.frame = 6
			3:
				home.play("Three")
				step.animation = "Three"
				step.frame = 4
			4:
				home.play("Four")
				step.animation = "Four"
				step.frame = 6
			5:
				home.play("Five")
				step.animation = "Five"
				step.frame = 6
			6:
				last()

func game_setup():
	get_tree().change_scene_to_file("res://BG/game.tscn")

func last():
	home.play("Last")
	bg.play("Last")
	step.play("Last")
	pointer.play("Six")

func _on_level_1_pressed() -> void:
	if !step.is_playing() && !Global.in_dialogue:
		AudioPlayer.playFX(button_fx, -12.0)
		if highlight.frame == 1:
			Global.level = 1
			game_setup()
		if Global.phrase == 0:
			Global.in_dialogue = true
			home.play("One")
			get_parent().DiBlogue(1)
			await get_tree().create_timer(0.25).timeout
			Global.phrase += 1
		else:
			highlight.frame = 1
			get_parent().DiBlogue(1)

func _on_level_2_pressed() -> void:
	if !step.is_playing() && !Global.in_dialogue:
		AudioPlayer.playFX(button_fx, -12.0)
		if highlight.frame == 2:
			Global.level = 2
			game_setup()
		if Global.phrase == 1:
			Global.in_dialogue = true
			step.play("Two")
			await step.animation_finished
			home.play("Two")
			get_parent().DiBlogue(2)
			await get_tree().create_timer(0.25).timeout
			Global.phrase += 1
		else:
			highlight.frame = 2
			get_parent().DiBlogue(2)

func _on_level_3_pressed() -> void:
	if !step.is_playing() && !Global.in_dialogue:
		AudioPlayer.playFX(button_fx, -12.0)
		if highlight.frame == 3:
			Global.level = 3
			game_setup()
		if Global.phrase == 2:
			Global.in_dialogue = true
			step.play("Three")
			await step.animation_finished
			home.play("Three")
			get_parent().DiBlogue(3)
			await get_tree().create_timer(0.25).timeout
			Global.phrase += 1
		else:
			highlight.frame = 3
			get_parent().DiBlogue(3)

func _on_level_4_pressed() -> void:
	if !step.is_playing() && !Global.in_dialogue:
		AudioPlayer.playFX(button_fx, -12.0)
		if highlight.frame == 4:
			Global.level = 4
			game_setup()
		if Global.phrase == 3:
			Global.in_dialogue = true
			step.play("Four")
			await step.animation_finished
			home.play("Four")
			get_parent().DiBlogue(4)
			await get_tree().create_timer(0.25).timeout
			Global.phrase += 1
		else:
			highlight.frame = 4
			get_parent().DiBlogue(4)

func _on_level_5_pressed() -> void:
	if !step.is_playing() && !Global.in_dialogue:
		AudioPlayer.playFX(button_fx, -12.0)
		if highlight.frame == 5:
			Global.level = 5
			game_setup()
		if Global.phrase == 4:
			Global.in_dialogue = true
			step.play("Five")
			await step.animation_finished
			home.play("Five")
			get_parent().DiBlogue(5)
			await get_tree().create_timer(0.25).timeout
			Global.phrase += 1
		else:
			highlight.frame = 5
			get_parent().DiBlogue(5)

func _on_level_6_pressed() -> void:
	if !step.is_playing() && !Global.in_dialogue:
		AudioPlayer.playFX(button_fx, -12.0)
		if highlight.frame == 6:
			Global.level = 6
			game_setup()
		if Global.phrase == 5:
			Global.in_dialogue = true
			get_parent().DiBlogue(6)
		else:
			highlight.frame = 6
			get_parent().DiBlogue(6)

func _past_go():
	Global.in_dialogue = true
	level_1.visible = false
	level_2.visible = false
	level_3.visible = false
	level_4.visible = false
	level_5.visible = false
	highlight.frame = 0
	step.play("Six")
	await step.animation_finished
	home.play("Last")
	end()
	await get_tree().create_timer(6).timeout
	Global.phrase += 1
