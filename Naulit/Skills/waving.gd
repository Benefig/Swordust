extends Area2D
@onready var anim_sprite: AnimatedSprite2D = %AnimSprite
@onready var col: CollisionShape2D = %Col

const burn_fx = preload("res://SFX/Naulit/Burn.wav")

var damage = 25.0
var dir = 0.0
var speed = 2.0

var accel: Vector2
var vel: Vector2 = Vector2.ZERO
var flip = false

func _ready() -> void:
	accel = Vector2(dir, 0)
	anim_sprite.flip_h = flip

func _physics_process(delta: float) -> void:
	vel += accel * delta * speed
	position += vel * delta
	

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		var push = body.position.x - position.x
		body.hurt(damage, push)
	anim_sprite.play("Burn")
	AudioPlayer.playFX(burn_fx, -8.0)
	vel = Vector2.ZERO
	call_deferred("coll")
	await get_tree().create_timer(0.5).timeout
	queue_free()

func coll():
	col.disabled = true
