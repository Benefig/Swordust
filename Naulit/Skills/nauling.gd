extends RigidBody2D
@onready var anim_sprite: AnimatedSprite2D = %AnimSprite
@onready var s_collision: CollisionShape2D = %SCollision
@onready var g_collision: CollisionShape2D = %GCollision
@onready var anim_player: AnimationPlayer = %AnimPlayer
@onready var sb_collision: CollisionShape2D = %SBCollision
@onready var gb_collision: CollisionShape2D = %GBCollision

const mush_fx = preload("res://SFX/Naulit/Mush.wav")
const burn_fx = preload("res://SFX/Naulit/Burn.wav")

var damage = 15.0
var state = 0
var health = 15.0
var forward = randf_range(1.2, 1.8)
var upward = -400.0
var dir = 0.0

func _ready() -> void:
	var force = Vector2(forward * dir, upward)
	apply_impulse(force)

func damaged(power: float):
	if health > 0:
		health -= power
		anim_player.play("Hit_flash")
		if health <= 0:
			call_deferred("col_end")
			if state == 0:
				anim_sprite.play("SBurn")
			else:
				anim_sprite.play("Burn")
			AudioPlayer.playFX(burn_fx, -8.0)
			await get_tree().create_timer(0.5).timeout
			queue_free()

func col_change():
	g_collision.disabled = false
	s_collision.disabled = true
	
	gb_collision.disabled = false
	sb_collision.disabled = true

func col_end():
	g_collision.disabled = true
	s_collision.disabled = true

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		var push = body.position.x - position.x
		body.hurt(damage, push)
		if body.can_def:
			damaged(health)
	elif body.is_in_group("Ground") && state == 0 && health > 0:
		damage = 10.0
		AudioPlayer.playFX(mush_fx, -8.0)
		anim_sprite.play("Idle")
		state = 1
		call_deferred("col_change")
