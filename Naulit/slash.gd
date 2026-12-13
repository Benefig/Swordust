extends State

@onready var box_l: CollisionShape2D = %BoxL
var can_transition: bool = false

const slash_fx = preload("res://SFX/Naulit/Slash.wav")

func enter():
	super.enter()
	owner.use_soul(1)
	owner.slash_count += 1
	await get_tree().create_timer(0.25).timeout
	if owner.buded < 4:
		anim_sprite.play("Slash")
		await get_tree().create_timer(0.56).timeout
		if owner.buded < 4:
			AudioPlayer.playFX(slash_fx, -10.0)
			owner.can_damaged = false
			call_deferred("coll")
			await get_tree().create_timer(0.11).timeout
			if owner.buded < 4:
				call_deferred("coll")
				await get_tree().create_timer(0.22).timeout
				if owner.buded < 4:
					call_deferred("coll")
					await get_tree().create_timer(0.11).timeout
					if owner.buded < 4:
						AudioPlayer.playFX(slash_fx, -12.0)
						call_deferred("coll")
						owner.can_damaged = true
						can_transition = true
	
func exit():
	super.exit()

func coll():
	if box_l.disabled:
		box_l.disabled = false
	else:
		box_l.disabled = true

func transition():
	if can_transition:
		can_transition = false
		if owner.soul <= 0:
			get_parent().change_state("Out")
		else:
			get_parent().change_state("Follow")
