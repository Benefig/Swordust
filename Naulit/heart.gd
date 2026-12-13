extends AnimatedSprite2D
@onready var lump_1: AnimatedSprite2D = %Lump1
@onready var lump_2: AnimatedSprite2D = %Lump2
@onready var lump_3: AnimatedSprite2D = %Lump3

var hearted = 0

func _ready() -> void:
	await get_tree().create_timer(1).timeout
	budding()
	
func budding():
	lump_1.play("Bud")
	await get_tree().create_timer(0.33).timeout
	lump_2.play("Bud")
	await get_tree().create_timer(0.33).timeout
	lump_3.play("Bud")
	await get_tree().create_timer(0.66).timeout
	play("Kek")
	await get_tree().create_timer(0.5).timeout
	lump_3.play("Eye")
	await lump_3.animation_finished
	lump_3.play("Idle")

func burn(num: int):
	match num:
		1:
			lump_3.play("Burn")
			lump_2.play("Eye")
			await lump_2.animation_finished
			lump_2.play("Idle")
		2:
			lump_2.play("Burn")
			lump_1.play("Eye")
			await lump_1.animation_finished
			lump_1.play("Idle")
		3:
			lump_1.play("Burn")
			play("Eye")
			await animation_finished
			play("Idle")
		4:
			play("Open")
		5:
			hearted += 1
			if hearted < 3:
				play("Close")
				await get_tree().create_timer(1).timeout
				budding()
			else:
				await get_tree().create_timer(4).timeout
				play("Burn")
