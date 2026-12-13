extends AnimatedSprite2D

var faded: bool

func swirl():
	faded = false
	play_backwards("Swirl")
	await animation_finished
	if !faded:
		play("Idle")

func fade():
	faded = true
	play("Swirl")
