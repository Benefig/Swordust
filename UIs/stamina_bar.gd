extends TextureProgressBar
@onready var exhaust_bar: TextureProgressBar = $ExhaustBar
@onready var timer: Timer = $Timer
@onready var cd: Timer = $CD

var stamina = 0: set = _set_stamina
var stamina_tween: Tween
var can_restore = true

func _set_stamina(new_stamina):
	var prev_stamina = stamina
	stamina = min(max_value, new_stamina)
	value = stamina
	
	if stamina < prev_stamina:
		can_restore = false
		if !cd.is_stopped():
			cd.stop()
		timer.start()
	else:
		exhaust_bar.value = stamina

func init_stamina(_stamina):
	stamina = _stamina
	max_value = stamina
	value = stamina
	exhaust_bar.max_value = stamina
	exhaust_bar.value = stamina

func _on_timer_timeout() -> void:
	if stamina_tween:
		stamina_tween.kill()
	stamina_tween = create_tween()
	stamina_tween.tween_property(exhaust_bar, "value", stamina, 0.25).set_trans(Tween.TRANS_SINE)
	cd.start()

func _on_cd_timeout() -> void:
	can_restore = true
