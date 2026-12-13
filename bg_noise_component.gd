extends Node3D

@onready var pos: Marker3D = $Marker3D
@onready var timer: Timer = $Timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	AudioManager.play_in_pos(AudioManager.Sounds.crowd, pos)
	
	timer.connect("timeout",_on_timeout)
	timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.

func _on_timeout():
	AudioManager.play_in_pos(AudioManager.Sounds.tableware,pos)
	timer.wait_time = randf_range(0.5,2)
