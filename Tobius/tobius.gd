extends CharacterBody2D

@onready var stat: Resource

const STAT_1 = preload("res://Tobius/Resources/stat1.tres")
const STAT_2 = preload("res://Tobius/Resources/stat2.tres")
const STAT_3 = preload("res://Tobius/Resources/stat3.tres")
const STAT_4 = preload("res://Tobius/Resources/stat4.tres")
const STAT_5 = preload("res://Tobius/Resources/stat5.tres")
const STAT_6 = preload("res://Tobius/Resources/stat6.tres")

var current_dialogue: Node2D

@onready var w_1: Node2D = %W1
@onready var w_2: Node2D = %W2
@onready var w_3: Node2D = %W3
@onready var w_4: Node2D = %W4
@onready var w_5: Node2D = %W5
@onready var w_6: Node2D = %W6

@onready var anim_sprite: AnimatedSprite2D = %AnimSprite
@onready var anim_player: AnimationPlayer = %AnimPlayer

@onready var atk_1: Timer = %Atk1
@onready var atk_2: Timer = %Atk2
@onready var atk: Timer = %Atk

@export_range(0, 1) var acceleration = 0.25
@export_range(0, 1) var deceleration = 0.5
var walk_speed = 80.0
var run_speed = 120.0
var tried_speed = 60.0

@export_range(0, 1) var jump_deceleration = 0.5
var jump_force = -360.0

var max_health = 240.0
var health = 240.0

@export var max_stamina = 100.0
var stamina = max_stamina
var stamina_rate = 20.0

@onready var slash_1: CollisionShape2D = %Slash1
@onready var slash_3: CollisionShape2D = %Slash3
@onready var collision: CollisionShape2D = %Collision
@onready var ray: RayCast2D = %Ray

@onready var health_bar: TextureProgressBar = %HealthBar
@onready var stamina_bar: TextureProgressBar = %StaminaBar

@onready var death_menu: Control = %death_menu
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var game_cam: Camera2D = %GameCam
@onready var bar: AnimationPlayer = %Bar

@onready var hurt_fx = preload("res://SFX/Tobius/Impact-Soundsnap.wav")
@onready var def_fx = preload("res://SFX/Tobius/Defend-freesound_community.wav")
@onready var step1_fx = preload("res://SFX/Tobius/Footstep_Dirt_00.wav")
@onready var step2_fx = preload("res://SFX/Tobius/Footstep_Dirt_01.wav")
@onready var step3_fx = preload("res://SFX/Tobius/Footstep_Dirt_02.wav")
@onready var jump_fx = preload("res://SFX/Tobius/Jump-leohpaz.wav")
@onready var land_fx = preload("res://SFX/Tobius/Jump-leohpaz.wav")
@onready var sword_fx = preload("res://SFX/Tobius/sword-sound-Karim-Nessim.wav")

var power = 10.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var speed = 80.0
var in_fall = false
var in_atk = false
var in_def = false

var in_hurt = false
var in_step = false
var in_tried = false

var can_def = false
var can_damaged = true

var push = 0.0
var bounce = 0.0
var knockback = 0.0
var go = 0.0

var overed = false

var can_sound = true
var run_cd = 2.5

func _ready() -> void:
	Global.can_pause = true
	z_index = 0
	match Global.level:
		1:
			stat = STAT_1
		2:
			stat = STAT_2
		3:
			stat = STAT_3
		4:
			stat = STAT_4
		5:
			stat = STAT_5
		6:
			stat = STAT_6
			
	run_cd = stat.run_cd
	
	anim_sprite.sprite_frames = stat.sprite_sheet
	
	power = stat.power
	max_health = stat.health
	health = max_health
	
	stamina_rate = stat.stamina_rate
	
	walk_speed = stat.speed
	run_speed = walk_speed * 1.5
	tried_speed = walk_speed * 0.75
	
	speed = walk_speed
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	anim_sprite.play("Idle")
	health_bar.init_health(health)
	stamina_bar.init_stamina(stamina)

func run_sound():
	if !can_sound:
		return
	else:
		can_sound = false
	var rand = randi_range(1,3)
	match rand:
		1:
			AudioPlayer.playFX(step1_fx, -12.0)
		2:
			AudioPlayer.playFX(step1_fx, -12.0)
		3:
			AudioPlayer.playFX(step1_fx, -12.0)
	await get_tree().create_timer(run_cd).timeout
	can_sound = true

func _physics_process(delta: float) -> void:
	var dir = Input.get_axis("Left", "Right")
	
	if !Global.in_dialogue && overed:
		win()
	
	if stamina <= 0 && !in_tried:
		in_tried = true
		if !bar.is_playing():
			bar.play("Tried")
		in_def = false
		speed = tried_speed
	
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if Input.is_action_just_released("Def"):
		in_def = false
	
	if !in_hurt && !overed && !Global.in_cutscene:
		if stamina_bar.can_restore && stamina < max_stamina && !in_def:
			stamina += stamina_rate * delta
			stamina_bar.stamina = stamina
			if stamina >= 30.0 && in_tried:
				in_tried = false
				if !bar.is_playing():
					bar.play_backwards("Tried")
		if dir < 0 && !anim_sprite.flip_h && !in_atk:
			anim_sprite.flip_h = true
			slash_1.position.x = -15.5
			slash_3.position.x = -14
			ray.target_position.x = -20.0
		elif dir > 0 && anim_sprite.flip_h && !in_atk:
			anim_sprite.flip_h = false
			slash_1.position.x = 15.5
			slash_3.position.x = 14
			ray.target_position.x = 20.0
		
		if velocity == Vector2.ZERO && !in_atk && !in_def:
			anim_sprite.play("Idle")
	
		if velocity.y > 0 && !in_fall && !in_atk && !in_def:
			in_fall = true
			anim_sprite.play("Fall")
		if is_on_floor() && in_fall:
			in_fall = false
			AudioPlayer.playFX(land_fx, -4.0)
			
		if Input.is_action_pressed("Def") && !in_def && !in_atk && !in_tried:
			in_fall = false
			anim_sprite.play("Defend")
			in_def = true
		elif Input.is_action_just_released("Def"):
			in_def = false
		
		if Input.is_action_pressed("Atk") && !in_atk && !in_tried:
			in_fall = false
			in_atk = true
			in_def = false
			step(dir)
			stamina -= 4.0
			stamina_bar.stamina = stamina
			if !atk.is_stopped():
				atk.stop()
			if !atk_2.is_stopped():
				atk_2.stop()
				anim_sprite.play("Atk3")
				await get_tree().create_timer(0.25).timeout
				AudioPlayer.playFX(sword_fx, 0.0)
				in_step = false
				call_deferred("slash", 3)
				await get_tree().create_timer(0.25).timeout
			elif !atk_1.is_stopped():
				atk_1.stop()
				anim_sprite.play("Atk2")
				await get_tree().create_timer(0.25).timeout
				AudioPlayer.playFX(sword_fx, -4.0)
				in_step = false
				call_deferred("slash", 2)
				await get_tree().create_timer(0.25).timeout
				atk_2.start()
			else:
				anim_sprite.play("Atk1")
				await get_tree().create_timer(0.25).timeout
				AudioPlayer.playFX(sword_fx, -4.0)
				in_step = false
				call_deferred("slash", 1)
				await get_tree().create_timer(0.25).timeout
				atk_1.start()
			atk.start()
		
		if Input.is_action_just_pressed("Jump") && is_on_floor():
			if !in_atk && !in_def:
				anim_sprite.play("Jump")
				AudioPlayer.playFX(jump_fx, -4.0)
			velocity.y = jump_force
		elif Input.is_action_just_released("Jump") && velocity.y < 0:
			velocity.y *= jump_deceleration
			
		if is_on_floor() && velocity.x && !in_def && !in_atk:
			if Input.is_action_pressed("Run") && !in_tried:
				stamina_bar.stamina = stamina
				anim_sprite.play("Run")
				speed = run_speed
				run_cd = stat.run_cd 
			else:
				anim_sprite.play("Walk")
				if !in_tried:
					speed = walk_speed
					run_cd = stat.run_cd * 1.5
				else:
					run_cd = stat.run_cd * 2.0
			run_sound()
	
	if in_hurt && health > 0:
		velocity.x = move_toward(velocity.x, push * 100.0 * knockback, 100.0 * acceleration)
		velocity.y = -bounce
	elif in_step && !ray.is_colliding() && !Global.in_dialogue:
		velocity.x = move_toward(velocity.x, go * 100.0, 100.0 * acceleration)
	elif dir && !in_hurt && !in_atk && !in_def && !Global.in_dialogue && !overed:
		velocity.x = move_toward(velocity.x, dir * speed, speed * acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0, speed * deceleration)
	
	move_and_slide()

func step(dir: int):
	in_step = true
	if dir == -1:
		anim_sprite.flip_h = true
		slash_1.position.x = -15.5
		slash_3.position.x = -14
		ray.target_position.x = -20.0
	elif dir == 1:
		anim_sprite.flip_h = false
		slash_1.position.x = 15.5
		slash_3.position.x = 14
		ray.target_position.x = 20.0
	if anim_sprite.flip_h:
		go = -0.75
	else:
		go = 0.75

func slash(num: int):
	if num == 3:
		power *= 2
		slash_1.disabled = false
		await get_tree().create_timer(0.2).timeout
		slash_1.disabled = true
		power /= 2
	else:
		slash_3.disabled = false
		await get_tree().create_timer(0.2).timeout
		slash_3.disabled = true

func hurt(damage: float, p: float):
	if health > 0 && can_damaged:
		set_collision_layer_value(1, false)
		in_hurt = true
		in_fall = false
		
		if p > 0:
			push = 1
		else:
			push = -1
		
		if in_def:
			if (push == 1 && anim_sprite.flip_h) || (push == -1 && !anim_sprite.flip_h):
				can_def = true
			else:
				can_def = false
		
		if can_def:
			stamina -= 6.0
			stamina_bar.stamina = stamina
			anim_sprite.stop()
			anim_sprite.play("Gaurd")
			AudioPlayer.playFX(def_fx, -16.0)
			bounce = 0
			knockback = 0.25
			damage /= 20.0
			game_cam.screen_shake(2, 0.125)
		else:
			in_def = false
			knockback = 1.0
			bounce = 50
			anim_sprite.play("Hurt")
			AudioPlayer.playFX(hurt_fx, -6.0)
			if in_atk:
				damage *= 1.25
				game_cam.screen_shake(6, 0.25)
			game_cam.screen_shake(4, 0.25)
		health -= damage
		health_bar.health = health
		
		if health <= 0:
			death()
		elif in_def:
			await get_tree().create_timer(0.25).timeout
			velocity.x = 0
			in_hurt = false
			set_collision_layer_value(1, true)
			can_def = false
		else:
			await get_tree().create_timer(0.25).timeout
			velocity.x = 0
			in_hurt = false
			anim_player.play("Flashing")
			await get_tree().create_timer(0.75).timeout
			anim_player.stop()
			set_collision_layer_value(1, true)

func death():
	Global.can_pause = false
	Global.in_dialogue = true
	AudioPlayer.play_music_level(3)
	move_to_front()
	game_cam.screen_shake(8, 0.2)
	Global.can_pause = false
	anim_sprite.play("Hurt")
	await anim_sprite.animation_finished
	animation_player.play("Darkness")
	anim_sprite.play("Death")
	await anim_sprite.animation_finished
	if(Global.current_level == Global.level):
		death_menu.appear("You've failed...", false)
	else:
		death_menu.appear("Why couldn't you..?", false)

func victory():
	Global.in_dialogue = true
	overed = true
	anim_sprite.play("Win")
	await anim_sprite.animation_finished
	match Global.level:
		1:
			current_dialogue = w_1
		2:
			current_dialogue = w_2
		3:
			current_dialogue = w_3
		4:
			current_dialogue = w_4
		5:
			current_dialogue = w_5
		6:
			current_dialogue = w_6
			get_parent()._the_end(1)
			await get_tree().create_timer(0.5).timeout
	current_dialogue._activate_dialogue()

func win():
	Global.in_dialogue = true
	if  Global.current_level < 6:
		if Global.current_level == Global.level:
			Global.current_level += 1
			death_menu.appear("You've saved the Day!", true)
		else:
			death_menu.appear("Had you really saved that day?", true)

func cut():
	health_bar.visible = false
	stamina_bar.visible = false

func _on_slash_body_entered(body: Node2D) -> void:
	body.damaged(power)

func _on_atk_timeout() -> void:
	in_atk = false
