extends Node


## Named players — add a new @onready + entry in `_players` when you add a sound node.
@onready var hit: AudioStreamPlayer = $Hit
@onready var spider_song: AudioStreamPlayer = $SpiderSong
@onready var uke_song: AudioStreamPlayer = $UkeSong

@onready var main_menu : AudioStreamPlayer = $MainMenu
@onready var background: AudioStreamPlayer = $BackgroundMusic

@onready var gpt: AudioStreamPlayer = $"60sGpt"
@onready var virgil: AudioStreamPlayer = $"60sVirgil"
@onready var lisa: AudioStreamPlayer = $"60sLisa"
@onready var vivi: AudioStreamPlayer = $"60sVivi"
@onready var leonard: AudioStreamPlayer = $"RaypunkLeonard"
@onready var gromuthar: AudioStreamPlayer = $"RaypunkGromuthar"
@onready var katrina: AudioStreamPlayer = $"RaypunkKatrina"
@onready var gemma_nile: AudioStreamPlayer = $RaypunkGemmaNile



@onready var virgil_voice: AudioStreamPlayer = $SfxVirgil
@onready var vivi_voice: AudioStreamPlayer = $SfxVivi


@onready var pencil_writing: AudioStreamPlayer = $PencilWriting
@onready var coffee_machine: AudioStreamPlayer = $CoffeeMachine
@onready var coffee_select_large: AudioStreamPlayer = $CoffeeSelectLargeDrink
@onready var coffee_select_medium: AudioStreamPlayer = $CoffeeSelectMediumDrink
@onready var coffee_select_small: AudioStreamPlayer = $CoffeeSelectSmallDrink
@onready var crowd: AudioStreamPlayer = $CrowdNoise
@onready var footsteps: AudioStreamPlayer = $Footsteps

@onready var tableware: Node = $Tableware
@onready var coffee_bag: Node = $CoffeeBag


var playing_sounds:Array
var time: float = 0.0
var _players: Dictionary[String, AudioStreamPlayer] = {}
var _current_music: AudioStreamPlayer
var _default_background_stream: AudioStream
var _default_coffee_machine_stream: AudioStream
var _background_volume_db: float = 0.0
@export var fade_time: float = .5


enum Sounds {pencil_writing,
		tableware,
		coffee_bag,
		coffee_machine,
		coffee_select_large,
		coffee_select_medium,
		coffee_select_small,
		crowd,
		 footsteps,
		gpt,
		virgil,
		lisa,
		vivi,
		leonard,
		gromuthar,
		katrina,
		gemma_nile,
		main_menu,
		virgil_voice,
		vivi_voice,
		background,
		}


func _ready() -> void:
	_default_background_stream = background.stream
	_default_coffee_machine_stream = coffee_machine.stream
	_players = {
		"hit": hit,
		"spider_song": spider_song,
		"uke_song": uke_song,
		"pencil_writing": pencil_writing,
		"coffee_machine": coffee_machine,
		"coffee_select_large": coffee_select_large,
		"coffee_select_medium": coffee_select_medium,
		"coffee_select_small": coffee_select_small,
		"crowd": crowd,
		"footsteps": footsteps,
		"gpt": gpt,
		"virgil": virgil,
		"gemma_nile": gemma_nile,
		"vivi": vivi,
		"leonard": leonard,
		"gromuthar": gromuthar,
		"katrina": katrina,
		"lisa": lisa,
		"main_menu": main_menu,
		"vivi_voice": vivi_voice,
		"virgil_voice": virgil_voice,
		"background": background,
	}
	

func restore_default_world_audio() -> void:
	background.stream = _default_background_stream
	_background_volume_db = 0.0
	background.volume_db = 0.0
	coffee_machine.stream = _default_coffee_machine_stream
	coffee_machine.pitch_scale = 1.0


func set_background_volume_db(db: float) -> void:
	_background_volume_db = db
	background.volume_db = db


func stop_current_music() -> void:
	if is_instance_valid(_current_music):
		await stop(_current_music)


## Plays a sound/music player by its @onready name, e.g. AudioManager.play("hit").
## Music names reuse `change()` so only one music track plays at a time.
func play(sound_name_enum: Sounds) -> void:
	var sound_name
	var player : AudioStreamPlayer
	
	if sound_name_enum == Sounds.background:
		change(Sounds.background)
		return
	elif sound_name_enum == Sounds.coffee_bag:
		sound_name = coffee_bag.select_random_var()
		player = sound_name
	else:
		sound_name= Sounds.find_key(sound_name_enum)
		player = _get_player(sound_name)
		
	if _current_music == player:
		return
	if player.bus == &"Music" and _current_music != null:
		if _current_music.bus == &"Music":
			change(sound_name_enum)
			return
	player.play()
	if player.bus == &"Music":
		_current_music = player


func play_in_pos(sound_name_enum:Sounds,sound_marker:Marker3D):
	var sound_name
	var player : AudioStreamPlayer
	if sound_name_enum == Sounds.tableware:
		sound_name = tableware.select_random_var()
		player = sound_name
	elif sound_name_enum == Sounds.coffee_bag:
		sound_name = coffee_bag.select_random_var()
		player = sound_name
	else:
		sound_name= Sounds.find_key(sound_name_enum)
		player = _get_player(sound_name)

	print(sound_name)
	var player_3d = AudioStreamPlayer3D.new()
	add_child(player_3d)
	
	player_3d.global_position = sound_marker.global_position
	player_3d.stream = player.stream
	player_3d.bus = player.bus
	player_3d.volume_db = player.volume_db
	player_3d.volume_linear = player.volume_linear
	player_3d.pitch_scale = player.pitch_scale
	player_3d.play()
	player_3d.connect("finished", func():
		player_3d.queue_free())

## Stops the current music (if any) and starts another music player by name.
func change(music_name_enum: Sounds) -> void:
	var music_name = Sounds.find_key(music_name_enum)
	var next_music : AudioStreamPlayer = _get_player(music_name)

	assert(next_music.bus == &"Music", "change() expects a Music bus player: %s" % music_name)
	if _current_music != null and _current_music.playing and _current_music != next_music:
		
		create_tween().tween_property(_current_music,"volume_linear",0,fade_time)
		await get_tree().create_timer(fade_time).timeout
		
		if _current_music == background:
			background.stream_paused = true
		else:
			_current_music.stop()
		
	if next_music.bus == &"Music":
		next_music.volume_db = _background_volume_db if next_music == background else 0.0
	if next_music == background:
		if background.get_playback_position() == 0:
			print("play")
			background.play()
		else:
			print("resume")
			background.stream_paused = false
	else:
		next_music.play()
	
	_current_music = next_music


## Stops a player by its @onready name.
func stop(player: AudioStreamPlayer) -> void:
	if not is_instance_valid(player):
		return
	var original_volume_db := player.volume_db
	if player.playing:
		var tween := create_tween()
		tween.tween_property(player, "volume_db", -50.0, fade_time)
		await tween.finished
	if is_instance_valid(player):
		player.stop()
		player.volume_db = original_volume_db
	if player == _current_music:
		_current_music = null


func _get_player(sound_name: String) -> AudioStreamPlayer:
	assert(_players.has(sound_name), "Unknown sound: %s" % sound_name)
	return _players[sound_name]
