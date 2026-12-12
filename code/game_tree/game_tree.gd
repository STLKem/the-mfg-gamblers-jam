extends Node

class_name GameTree

############ WORLDS #############

var first_time_period_packed_scene: PackedScene = preload("res://code/worlds/first_time_period/first_time_period.tscn")
var current_scene: Node3D

############## UI #############

@onready var markdown_book: Control = $UI/MarkdownBook
@onready var screen_fade: ScreenFade = $"Menus/screen fade"
@onready var worlds_container: Node3D = $world
@export var main_menu: PackedScene = preload("res://code/ui/main_menu/main_menu.tscn")
@export var settings_menu: PackedScene = preload("res://code/ui/settings/settings/settings.tscn")
@export var credits_menu: PackedScene = preload("res://code/ui/credits/credits.tscn")

#TODO good for debugging/testing, but should likely be removed eventually
@export var starting_day: int = 1
var current_day: int:
	set(value):
		markdown_book.set_day(value)
		current_day = value


func _ready() -> void:

	var menu_instance = main_menu.instantiate()
	add_child(menu_instance)

	menu_instance.start_button_pressed.connect(_on_start_button_pressed)
	menu_instance.settings_button_pressed.connect(_on_settings_button_pressed)
	menu_instance.credits_button_pressed.connect(_on_credits_button_pressed)


	GlobalSignals.timeloop_initiated.connect(_on_timeloop_initiated)
	GlobalSignals.show_markdown_book.connect(_show_markdown_book)
	markdown_book.visible = false
	self.current_day = self.starting_day
	
	_start_next_scene()


func _on_start_button_pressed() -> void:
	first_time_period_packed_scene.instantiate()
	get_tree().change_scene_to_file("res://code/worlds/first_time_period/first_time_period.tscn")

func _on_settings_button_pressed() -> void:
	settings_menu.instantiate()
	get_tree().change_scene_to_file("res://code/ui/settings/settings/settings.tscn")

func _on_credits_button_pressed() -> void:
	credits_menu.instantiate()
	get_tree().change_scene_to_file("res://code/ui/credits/credits.tscn")


func _on_timeloop_initiated() -> void:
	if GlobalConstants.current_npc_count <= 0:
		if current_day >= 4 and markdown_book.compare_to_key(GlobalConstants.markdown_key):
			#TODO change current_scene
			current_day = 1
			markdown_book.reset_states()
			print("travelling through time")
			#TODO change to a new func to allow animation or smth
			_start_next_scene()
		current_day += 1
		await screen_fade.fade_out()
		_start_next_scene()
		await screen_fade.fade_in()

func _show_markdown_book() -> void:
	markdown_book.visible = true

func _on_markdown_book_selction_confirmed() -> void:
	markdown_book.visible = false
	## here was ending the day after confirming choice
	#await screen_fade.fade_out()
	#_start_next_scene()
	#await screen_fade.fade_in()

func _start_next_scene() -> void:
	if current_scene:
		current_scene.queue_free()
	
	current_scene = first_time_period_packed_scene.instantiate()
	worlds_container.add_child(current_scene)
