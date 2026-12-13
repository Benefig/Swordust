extends AudioStreamPlayer

const menu_music = preload("res://Music/Menu.mp3")
const map_music = preload("res://Music/Map.wav")
const town_music = preload("res://Music/Town.wav")
const boss_music = preload("res://Music/Boss.wav")
const last_music = preload("res://Music/LastFight-TAD.mp3")

var music_to_play: AudioStream
var music_volume: float

func _play_music(music: AudioStream, volume = 0.0):
	if stream == music:
		return
	stream = music
	volume_db = volume
	play()

func play_music_level(num: int):
	match num:
		1:
			music_to_play = menu_music
			music_volume = -8.0
		2:
			music_to_play = map_music
			music_volume = 0.0
		3:
			music_to_play = town_music
			music_volume = -8.0
		4:
			music_to_play = boss_music
			music_volume = -16.0
		5:
			music_to_play = last_music
			music_volume = -8.0
	_play_music(music_to_play, music_volume)

func playFX(Stream: AudioStream, volume: float = 0.0):
	var fx_player = AudioStreamPlayer.new()
	var rand = randf_range(0.75,1.25)
	fx_player.stream = Stream
	fx_player.name = "FX_PLAYER"
	fx_player.volume_db = volume * rand
	add_child(fx_player)
	fx_player.play()
	
	await fx_player.finished
	fx_player.queue_free()
