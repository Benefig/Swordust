extends State

const burn_fx = preload("res://SFX/Naulit/Burn.wav")

func enter():
	super.enter()
	Global.can_pause = false
	owner.health = 0
	owner.buded = 5
	owner.player.can_damaged = false
	anim_sprite.play("Death")
	owner.game.battle_end()
	await get_tree().create_timer(4.5).timeout
	AudioPlayer.playFX(burn_fx, -6.0)
	await anim_sprite.animation_finished
	owner.player.victory()
