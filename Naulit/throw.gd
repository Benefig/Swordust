extends State

@export var nauling_node: PackedScene
const throw_fx = preload("res://SFX/Naulit/Throw.wav")

var can_transition: bool = false
var dis: float

func enter():
	super.enter()
	owner.use_soul(4)
	if owner.buded < 4:
		anim_sprite.play("Throw")
		await get_tree().create_timer(0.33).timeout
		AudioPlayer.playFX(throw_fx, -8.0)
		if owner.buded < 4:
			await get_tree().create_timer(0.55).timeout
			if owner.buded < 4:
				throw()
				await anim_sprite.animation_finished
				if owner.buded < 4:
					anim_sprite.play("Idle")
					await get_tree().create_timer(3).timeout
					if owner.buded < 4:
						can_transition = true

func throw():
	if anim_sprite.flip_h:
		dis = owner.dir.length() * -1
	else:
		dis = owner.dir.length()
	var nauling1 = nauling_node.instantiate()
	nauling1.global_position = %N1.global_position
	nauling1.dir = dis
	var nauling2 = nauling_node.instantiate()
	nauling2.global_position = %N2.global_position
	nauling2.dir = dis
	get_tree().current_scene.add_child(nauling1)
	get_tree().current_scene.add_child(nauling2)
	
func transition():
	if can_transition:
		can_transition = false
		if owner.soul <= 0:
			get_parent().change_state("Out")
		else:
			get_parent().change_state("Follow")
