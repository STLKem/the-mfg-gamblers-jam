extends Node

## Named players — add a new @onready + entry in `_players` when you add a sound node.
@onready var hit: AudioStreamPlayer = $Hit
@onready var spider_song: AudioStreamPlayer = $SpiderSong
@onready var uke_song: AudioStreamPlayer = $UkeSong

var _players: Dictionary[String, AudioStreamPlayer] = {}
var _current_music: AudioStreamPlayer


func _ready() -> void:
	_players = {
		"hit": hit,
		"spider_song": spider_song,
		"uke_song": uke_song,
	}


## Plays a sound/music player by its @onready name, e.g. AudioManager.play("hit").
## Music names reuse `change()` so only one music track plays at a time.
func play(sound_name: String) -> void:
	var player := _get_player(sound_name)
	if player.bus == &"Music":
		change(sound_name)
		return
	player.play()


## Stops the current music (if any) and starts another music player by name.
func change(music_name: String) -> void:
	var next_music := _get_player(music_name)
	assert(next_music.bus == &"Music", "change() expects a Music bus player: %s" % music_name)
	if _current_music != null and _current_music.playing and _current_music != next_music:
		_current_music.stop()
	next_music.play()
	_current_music = next_music


## Stops a player by its @onready name.
func stop(sound_name: String) -> void:
	var player := _get_player(sound_name)
	player.stop()
	if player == _current_music:
		_current_music = null


func _get_player(sound_name: String) -> AudioStreamPlayer:
	assert(_players.has(sound_name), "Unknown sound: %s" % sound_name)
	return _players[sound_name]
