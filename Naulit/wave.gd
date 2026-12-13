extends State

var can_transition: bool = false
@export var waving_node_tall: PackedScene
@export var waving_node_short: PackedScene
const wave_fx = preload("res://SFX/Naulit/Wave.wav")
var dis: float

func enter():
	super.enter()
	owner.use_soul(3)
	if owner.buded < 4:
		anim_sprite.play("Wave")
		await get_tree().create_timer(1).timeout
		if owner.buded < 4:
			await wave()
			if owner.buded < 4:
				can_transition = true

func wave():
	if anim_sprite.flip_h:
		dis = -1
	else:
		dis = 1
	var waving
	var chance = randi_range(0,100)
	if chance <= 30:
		waving = waving_node_short.instantiate()
		dis *= 240.0
	elif chance <= 60:
		waving = waving_node_tall.instantiate()
		dis *= 160.0
	elif chance <= 80:
		waving = waving_node_short.instantiate()
		dis *= -240.0
	else:
		waving = waving_node_tall.instantiate()
		dis *= -160.0
	waving.global_position = %N3.global_position
	waving.dir = dis
	if chance > 60:
		waving.flip = true
		if anim_sprite.flip_h:
			waving.global_position.x = -176
		else:
			waving.global_position.x = 176
	AudioPlayer.playFX(wave_fx, -8.0)
	get_tree().current_scene.add_child(waving)
	await anim_sprite.animation_finished
	if owner.buded < 4:
		anim_sprite.play("Idle")
		await get_tree().create_timer(1.0).timeout
	

func transition():
	if can_transition:
		can_transition = false
		if owner.soul <= 0:
			get_parent().change_state("Out")
		else:
			get_parent().change_state("Follow")
