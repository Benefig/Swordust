extends CharacterBody2D
@onready var anim_sprite: AnimatedSprite2D = %AnimSprite
@onready var anim_player: AnimationPlayer = %AnimPlayer

@onready var box_l: CollisionShape2D = %BoxL

@onready var heart: AnimatedSprite2D = %Heart
@onready var heart_anim: AnimationPlayer = %HeartAnimation
@onready var arrow: AnimatedSprite2D = %Arrow
@onready var label: Label = %Label

@onready var soul_container: Node2D = %SoulContainer

@onready var game: Node2D = get_parent()
@onready var player: CharacterBody2D = get_parent().find_child("Tobius")
@onready var game_cam: Camera2D = %GameCam

const soul_fx = preload("res://SFX/Naulit/Soul.wav")

var dir: Vector2 = Vector2.ZERO
var in_dash = false
var damage = 10.0
var max_health = 540.0
var soul = 13
var speed = 45.0
var slash_count = 0
var dash_count = 0
var buded = 0
var set_dmg = 40.0
var can_damaged = true
var dmg = 0.0

var started = false
var ended = false
var hered = false

var soul_list: Array[AnimatedSprite2D]

var health = max_health:
	set(value):
		health = value

func _ready() -> void:
	set_physics_process(false)
	can_damaged = false
	await get_tree().create_timer(2).timeout
	can_damaged = true
	for child in soul_container.get_children():
		soul_list.append(child)

#func _unhandled_input(_event: InputEvent) -> void:
	#if Input.is_action_just_pressed("Test"):
		#find_child("FiniteStateMachine").change_state("Death")

func cut():
	soul_container.visible = false
	heart.visible = false

func damaged(power: float):
	if health > 0 && can_damaged:
		dmg += power
		if !started:
			started = true
			game.battle_start()
			anim_player.stop()
			arrow.visible = false
			label.visible = false
		match buded:
			0:
				heart_anim.play("Hurt3")
			1:
				heart_anim.play("Hurt2")
			2:
				heart_anim.play("Hurt1")
			3:
				heart_anim.play("Hurt4")
			4:
				heart_anim.play("Hurt4")
		if dmg >= set_dmg:
			dmg = 0
			buded += 1
			
			if buded < 5:
				health -= set_dmg
			heart.burn(buded)
			
			if buded == 5:
				health -= set_dmg
				set_dmg = 40.0
			if buded == 3:
				set_dmg = 50.0
			elif buded == 4:
				find_child("FiniteStateMachine").change_state("Open")
				set_dmg = 10.0
			else:
				set_dmg = 40.0
		%AnimPlayer.play("Hit_flash")

func use_soul(amount: int):
	AudioPlayer.playFX(soul_fx, -8.0)
	for i in range(amount):
		if soul <= 0:
			break
		soul_list[soul-1].fade()
		soul-=1

func re_soul():
	AudioPlayer.playFX(soul_fx, -8.0)
	soul = 0
	for i in range(13):
		soul_list[soul].swirl()
		soul+=1
	

func _on_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		var push = body.position.x - position.x
		body.hurt(damage, push)

func _process(_delta: float) -> void:
	if!hered && !Global.in_dialogue:
		hered = true
		label.visible = true
		arrow.visible = true
		anim_player.play("Here")
	
	dir.x = player.position.x - position.x
	
	if health > 0 && !in_dash:
		if dir.x < 0:
			anim_sprite.flip_h = true
			%N1.position.x = 43
			%N2.position.x = 43
			%N3.position.x = -27
			box_l.position.x = -26
		else:
			anim_sprite.flip_h = false
			%N1.position.x = -43
			%N2.position.x = -43
			%N3.position.x = 27
			box_l.position.x = 26
	
	if player.health <= 0 && !ended:
		ended = true
		buded = 5
		label.visible = false
		arrow.visible = false
		find_child("FiniteStateMachine").change_state("Idle")

func _physics_process(delta: float) -> void:
	velocity = dir.normalized() * speed
	move_and_collide(velocity * delta)
