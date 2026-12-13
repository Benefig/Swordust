extends State
var can_transition: bool = true

func enter():
	super.enter()
	if owner.started:
		anim_sprite.play("Idle")

func transition():
	if owner.started && can_transition && owner.player.health > 0:
		can_transition = false
		await get_tree().create_timer(1).timeout
		owner.re_soul()
		anim_sprite.play("Ready")
		await get_tree().create_timer(1).timeout
		get_parent().change_state("Follow")
