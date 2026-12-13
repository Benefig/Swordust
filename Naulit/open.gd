extends State

func enter():
	super.enter()
	owner.can_damaged = false
	owner.use_soul(13)
	anim_sprite.play("Open")
	await anim_sprite.animation_finished
	owner.can_damaged = true
	

func transition():
	if owner.buded > 4 && owner.can_damaged:
		owner.can_damaged = false
		if owner.health > 0:
			owner.game_cam.screen_shake(8, 0.5)
			anim_sprite.play_backwards("Open")
			await anim_sprite.animation_finished
			owner.re_soul()
			await get_tree().create_timer(1.25).timeout
			owner.buded = 0
			owner.can_damaged = true
			get_parent().change_state("Follow")
		else:
			get_parent().change_state("Death")
