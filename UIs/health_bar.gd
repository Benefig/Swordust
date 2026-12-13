extends TextureProgressBar
@onready var damage_bar: TextureProgressBar = $DamageBar
@onready var timer: Timer = $Timer

var health = 0: set = _set_health
var health_tween: Tween

func _set_health(new_health):
	var prev_health = health
	health = min(max_value, new_health)
	value = health
	
	if health < prev_health:
		timer.start()
	else:
		damage_bar.value = health

func init_health(_health):
	health = _health
	max_value = health
	value = health
	damage_bar.max_value = health
	damage_bar.value = health

func _on_timer_timeout() -> void:
	if health_tween:
		health_tween.kill()
	health_tween = create_tween()
	health_tween.tween_property(damage_bar, "value", health, 0.5).set_trans(Tween.TRANS_SINE)
