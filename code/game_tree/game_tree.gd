extends Node

class_name GameTree

############ WORLDS #############

var first_time_period_packed_scene: PackedScene = preload("res://code/worlds/first_time_period/first_time_period.tscn")
var current_scene: Node3D

############## UI #############

@onready var screen_fade: ScreenFade = $"Menus/screen fade"
@onready var worlds_container: Node3D = $world

func _ready() -> void:
	GlobalSignals.timeloop_initiated.connect(_on_timeloop_initiated)
	
	_start_next_scene()

func _on_timeloop_initiated() -> void:
	await screen_fade.fade_out()
	_start_next_scene()
	await screen_fade.fade_in()


func _start_next_scene() -> void:
	if current_scene:
		current_scene.queue_free()
	
	current_scene = first_time_period_packed_scene.instantiate()
	worlds_container.add_child(current_scene)
