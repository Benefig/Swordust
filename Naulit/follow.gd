extends State

func enter():
	super.enter()
	owner.set_physics_process(true)
	anim_sprite.play("Walk")

func exit():
	super.exit()
	owner.set_physics_process(false)

func transition():
	var distance = owner.dir.length()
	
	if distance > 120 || owner.slash_count >= 3:
		get_parent().change_state("Dash")
	elif distance < 45:
		get_parent().change_state("Slash")
