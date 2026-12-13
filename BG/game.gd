extends Node2D
@onready var bgb: AnimatedSprite2D = %BGB
@onready var bgf: AnimatedSprite2D = %BGF
@onready var mid_cloud: AnimatedSprite2D = %MidCloud
@onready var smol_cloud: AnimatedSprite2D = %SmolCloud

@onready var naulit: CharacterBody2D = %Naulit
@onready var tobius: CharacterBody2D = %Tobius

@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var game_cam: Camera2D = %GameCam
@onready var death_menu: Control = %death_menu
@onready var ending: Sprite2D = %Ending
@onready var pause_menu: Control = %PauseMenu

@onready var fe_1: Node2D = %FE1
@onready var f_1: Node2D = %F1
@onready var fe_2: Node2D = %FE2
@onready var f_2: Node2D = %F2
@onready var fe_3: Node2D = %FE3
@onready var f_3: Node2D = %F3
@onready var fe_4: Node2D = %FE4
@onready var f_4: Node2D = %F4
@onready var fe_5: Node2D = %FE5
@onready var f_5: Node2D = %F5
@onready var fe_6: Node2D = %FE6
@onready var f_6: Node2D = %F6

@onready var ed_1: Node2D = %ED1
@onready var ed_2: Node2D = %ED2
@onready var ed_3: Node2D = %ED3

var current_dialogue: Node2D

func DiFlogue():
	if Global.level <= Global.cutscened:
		match Global.level:
			1:
				current_dialogue = f_1
			2:
				current_dialogue = f_2
			3:
				current_dialogue = f_3
			4:
				current_dialogue = f_4
			5:
				current_dialogue = f_5
			6:
				current_dialogue = f_6
	else:
		match Global.level:
			1:
				current_dialogue = fe_1
			2:
				current_dialogue = fe_2
			3:
				current_dialogue = fe_3
			4:
				current_dialogue = fe_4
			5:
				current_dialogue = fe_5
			6:
				current_dialogue = fe_6
		Global.cutscened += 1
	current_dialogue._activate_dialogue()

func _ready() -> void:
	Global.in_dialogue = true
	Global.can_pause = true
	Global.in_cutscene = false
	AudioPlayer.play_music_level(3)
	BG()
	DiFlogue()

func BG():
	match Global.level:
		1:
			bgb.animation = "Dawn"
			bgf.animation = "Dawn"
			mid_cloud.animation = "1"
			smol_cloud.animation = "1"
		2:
			bgb.animation = "Day"
			bgf.animation = "Day"
			mid_cloud.animation = "2"
			smol_cloud.animation = "2"
		3:
			bgb.animation = "Noon"
			bgf.animation = "Noon"
			mid_cloud.animation = "3"
			smol_cloud.animation = "3"
		4:
			bgb.animation = "Afternoon"
			bgf.animation = "Afternoon"
			mid_cloud.animation = "4"
			smol_cloud.animation = "4"
		5:
			bgb.animation = "Dusk"
			bgf.animation = "Dusk"
			mid_cloud.animation = "5"
			smol_cloud.animation = "5"
		6:
			bgb.animation = "Dawn"
			bgf.animation = "Dawn"
			mid_cloud.animation = "1"
			smol_cloud.animation = "1"

func battle_start():
	bgb.frame = 1
	bgf.frame = 1
	mid_cloud.frame = 1
	smol_cloud.frame = 1
	game_cam.screen_shake(10, 0.5)
	animation_player.play("Flame")
	AudioPlayer.play_music_level(4)
	
func battle_end():
	bgb.frame = 0
	bgf.frame = 0
	mid_cloud.frame = 0
	smol_cloud.frame = 0
	game_cam.screen_shake(10, 0.5)
	animation_player.play_backwards("Flame")
	AudioPlayer.play_music_level(2)

func _choices(num: int):
	Global.in_cutscene = true
	await get_tree().create_timer(0.5).timeout
	match num:
		1:
			ed_1._activate_dialogue()
			Global.in_cutscene = false
		2:
			_the_end(2)
			await get_tree().create_timer(0.5).timeout
			ed_2._activate_dialogue()
		3:
			_the_end(3)
			await get_tree().create_timer(0.5).timeout
			ed_3._activate_dialogue()

func _the_end(num: int):
	pause_menu.visible = false
	tobius.cut()
	naulit.cut()
	AudioPlayer.play_music_level(5)
	match num:
		1:
			ending.frame = 0
		2:
			ending.frame = 1
		3:
			ending.frame = 2
	animation_player.play("Win")

	
func _ending(num: int):
	match num:
		1:
			death_menu.appear("Ending1:\nDusty Sword", false)
		2:
			death_menu.appear("Ending2:\nSword on the Dust", false)
		3:
			death_menu.appear("Ending3:\nThe Dust-alighted Sword", false)
