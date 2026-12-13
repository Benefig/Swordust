extends Control
@onready var label: Label = %Label
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var mano: Sprite2D = %Mano
@onready var pointer: AnimatedSprite2D = %Pointer
@onready var game_cam: Camera2D = %GameCam

@onready var button_fx = preload("res://SFX/Dialogue/Menu_Select.wav")

func appear(s: String, state: bool):
	label.text = s
	mano.frame = 0
	if state:
		animation_player.play("Here1")
	else:
		animation_player.play("Here2")
	await animation_player.animation_finished
	animation_player.play("Show")
	await animation_player.animation_finished
	game_cam.screen_shake(4, 0.5)
	pointer.play("Idle")

func _on_map_pressed() -> void:
	AudioPlayer.playFX(button_fx, -12.0)
	if mano.frame == 1:
		await get_tree().process_frame
		get_tree().call_deferred("change_scene_to_file", "res://map.tscn")
	mano.frame = 1


func _on_menu_pressed() -> void:
	AudioPlayer.playFX(button_fx, -12.0)
	if mano.frame == 2:
		await get_tree().process_frame
		get_tree().call_deferred("change_scene_to_file", "res://menu.tscn")
	mano.frame = 2


func _on_restart_pressed() -> void:
	AudioPlayer.playFX(button_fx, -12.0)
	if mano.frame == 3:
		await get_tree().process_frame
		get_tree().call_deferred("reload_current_scene")
	mano.frame = 3
