extends State

@onready var pivot: Node2D = %Pivot
@onready var beam: AnimatedSprite2D = %Beam
@onready var box_xl: CollisionShape2D = %BoxXL

const beam_fx = preload("res://SFX/Naulit/Beam.wav")

var can_transition: bool = false

func enter():
	super.enter()
	owner.use_soul(8)
	owner.dash_count = 0
	if owner.buded < 4:
		anim_sprite.play("Beam")
		await anim_sprite.animation_finished
		if owner.buded < 4:
			if anim_sprite.flip_h:
				pivot.position.x = 3
				pivot.rotation_degrees = 0
			else:
				pivot.position.x = -3
				pivot.rotation_degrees = 180
			beam.play("Fuga")
			await get_tree().create_timer(1.6).timeout
			if owner.buded < 4:
				owner.can_damaged = false
				AudioPlayer.playFX(beam_fx, -2.0)
				owner.damage = 20.0
				call_deferred("coll")
				await get_tree().create_timer(2.0).timeout
				call_deferred("coll")
				beam.play("Close")
				await beam.animation_finished
				anim_sprite.play_backwards("Beam")
				await anim_sprite.animation_finished
				owner.can_damaged = true
				can_transition = true
			else:
				beam.play("Close")

func exit():
	super.exit()
	owner.damage = 10.0

func coll():
	if box_xl.disabled:
		box_xl.disabled = false
	else:
		box_xl.disabled = true

func transition():
	if can_transition:
		can_transition = false
		if owner.soul <= 0:
			get_parent().change_state("Out")
		else:
			get_parent().change_state("Follow")
