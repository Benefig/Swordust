extends Node2D

@onready var re_1: Node2D = %RE1
@onready var r_1: Node2D = %R1
@onready var re_2: Node2D = %RE2
@onready var r_2: Node2D = %R2
@onready var re_3: Node2D = %RE3
@onready var r_3: Node2D = %R3
@onready var re_4: Node2D = %RE4
@onready var r_4: Node2D = %R4
@onready var re_5: Node2D = %RE5
@onready var r_5: Node2D = %R5
@onready var re_6: Node2D = %RE6
@onready var r_6: Node2D = %R6

@onready var be_1: Node2D = %BE1
@onready var b_1: Node2D = %B1
@onready var bp_1: Node2D = %BP1
@onready var be_2: Node2D = %BE2
@onready var b_2: Node2D = %B2
@onready var bp_2: Node2D = %BP2
@onready var be_3: Node2D = %BE3
@onready var b_3: Node2D = %B3
@onready var bp_3: Node2D = %BP3
@onready var be_4: Node2D = %BE4
@onready var b_4: Node2D = %B4
@onready var bp_4: Node2D = %BP4
@onready var be_5: Node2D = %BE5
@onready var b_5: Node2D = %B5
@onready var bp_5: Node2D = %BP5
@onready var be_6: Node2D = %BE6
@onready var b_6: Node2D = %B6
@onready var bp_6: Node2D = %BP6

var current_dialogue: Node2D

func DiRlogue():
	if Global.current_level == Global.phrase:
		match Global.current_level:
			1:
				current_dialogue = r_1
			2:
				current_dialogue = r_2
			3:
				current_dialogue = r_3
			4:
				current_dialogue = r_4
			5:
				current_dialogue = r_5
			6:
				current_dialogue = r_6
	else:
		match Global.current_level:
			1:
				current_dialogue = re_1
			2:
				current_dialogue = re_2
			3:
				current_dialogue = re_3
			4:
				current_dialogue = re_4
			5:
				current_dialogue = re_5
			6:
				current_dialogue = re_6
	current_dialogue._activate_dialogue()

func DiBlogue(bum: int):
	if Global.current_level > bum:
		match bum:
			1:
				current_dialogue = bp_1
			2:
				current_dialogue = bp_2
			3:
				current_dialogue = bp_3
			4:
				current_dialogue = bp_4
			5:
				current_dialogue = bp_5
			6:
				current_dialogue = bp_6
	elif Global.current_level == Global.phrase:
		match bum:
			1:
				current_dialogue = b_1
			2:
				current_dialogue = b_2
			3:
				current_dialogue = b_3
			4:
				current_dialogue = b_4
			5:
				current_dialogue = b_5
			6:
				current_dialogue = b_6
	else:
		match bum:
			1:
				current_dialogue = be_1
			2:
				current_dialogue = be_2
			3:
				current_dialogue = be_3
			4:
				current_dialogue = be_4
			5:
				current_dialogue = be_5
			6:
				current_dialogue = be_6
	current_dialogue._activate_dialogue()

func _ready() -> void:
	Global.in_dialogue = true
	Global.in_cutscene = false
	AudioPlayer.play_music_level(2)
	await get_tree().create_timer(0.8).timeout
	DiRlogue()
	
