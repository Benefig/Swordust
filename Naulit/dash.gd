extends State

@onready var box_t: CollisionShape2D = %BoxT
@onready var box_s: CollisionShape2D = %BoxS

var can_transition: bool = false
var point: float

func enter():
	super.enter()
	owner.use_soul(1)
	if owner.buded < 4:
		owner.in_dash = true
		owner.can_damaged = false
		owner.slash_count = 0
		owner.dash_count += 1
		call_deferred("col_s")
		owner.damage = 15.0
		anim_sprite.play("PDash")
		await anim_sprite.animation_finished
		if owner.buded < 4:
			anim_sprite.play("Dash")
			await dash()
			call_deferred("col_t")
			if owner.buded < 4:
				can_transition = true

func exit():
	super.exit()
	owner.damage = 10.0
	owner.in_dash = false
	owner.can_damaged = true

func col_s():
	box_t.disabled = true
	box_s.disabled = false

func col_t():
	box_t.disabled = false
	box_s.disabled = true

func dash():
	if player.global_position.x - global_position.x > 0:
		point = 180.0
	else:
		point = -180.0
	var dis = abs(global_position.x - point)
	var t = dis/360.0
	var p = max(0.25, t * 0.9)
	var tween = create_tween()
	tween.tween_property(owner, "global_position:x", point, p)
	await tween.finished

func transition():
	if can_transition:
		can_transition = false
		var chance = randi_range(0,100)
		if owner.soul <= 0:
			get_parent().change_state("Out")
		elif owner.dash_count >= 8:
			get_parent().change_state("Beam")
		elif chance <= 15:
			get_parent().change_state("Follow")
		elif chance <= 50:
			get_parent().change_state("Throw")
		elif chance <= 90:
			get_parent().change_state("Wave")
		else:
			get_parent().change_state("Beam")
	
