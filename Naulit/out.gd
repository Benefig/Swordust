extends State

var can_transition: bool = false

func enter():
	super.enter()
	anim_sprite.play("Out")
	await get_tree().create_timer(3).timeout
	if owner.buded < 4:
		owner.re_soul()
		await get_tree().create_timer(1.25).timeout
		if owner.buded < 4:
			can_transition = true

func transition():
	if can_transition:
		can_transition = false
		get_parent().change_state("Follow")
