extends Control
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var swing: AnimationPlayer = %Swing
@onready var menu: Sprite2D = %Menu
@onready var pin: Sprite2D = %Pin

@onready var button_fx = preload("res://SFX/Dialogue/Menu_Select.wav")

var in_use = false

func _ready() -> void:
	animation_player.play_backwards("Blur")

func pause():
	AudioPlayer.playFX(button_fx, -12.0)
	in_use = true
	get_tree().paused = true
	menu.frame = 0
	pin.frame = 1
	animation_player.play("Blur")
	swing.play("Swoosh")
	await swing.animation_finished
	swing.play("Swing")
	await swing.animation_finished
	pin.frame = 2
	in_use = false
	

func resume():
	AudioPlayer.playFX(button_fx, -12.0)
	in_use = true
	get_tree().paused = false
	pin.frame = 3
	animation_player.play_backwards("Blur")
	swing.play_backwards("Swoosh")
	await swing.animation_finished
	pin.frame = 0
	in_use = false

func map():
	AudioPlayer.playFX(button_fx, -12.0)
	if menu.frame == 1:
		get_tree().paused = false
		await get_tree().process_frame
		get_tree().call_deferred("change_scene_to_file", "res://map.tscn")
	else:
		menu.frame = 1
		
func main():
	AudioPlayer.playFX(button_fx, -12.0)
	if menu.frame == 2:
		get_tree().paused = false
		await get_tree().process_frame
		get_tree().call_deferred("change_scene_to_file", "res://menu.tscn")
	else:
		menu.frame = 2
func quit():
	AudioPlayer.playFX(button_fx, -12.0)
	if menu.frame == 4:
		get_tree().paused = false
		await get_tree().process_frame
		get_tree().call_deferred("quit")
	else:
		menu.frame = 4

func restart():
	AudioPlayer.playFX(button_fx, -12.0)
	if menu.frame == 3:
		get_tree().paused = false
		await get_tree().process_frame
		get_tree().call_deferred("reload_current_scene")
	else:
		menu.frame = 3

func _on_pause_pressed() -> void:
	if !in_use && Global.can_pause && !Global.in_dialogue:
		if !get_tree().paused:
			pause()
		else:
			resume()

func _input(_event):
	if Input.is_action_just_pressed("Esc") && !in_use && Global.can_pause && !Global.in_dialogue:
		if !get_tree().paused:
			pause()
		else:
			resume()

func _on_map_pressed() -> void:
	map()

func _on_main_pressed() -> void:
	main()

func _on_quit_pressed() -> void:
	quit()

func _on_restart_pressed() -> void:
	restart()
