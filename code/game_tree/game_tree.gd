extends Node

class_name GameTree

############ WORLDS #############

var first_time_period_packed_scene: PackedScene = preload("res://code/worlds/first_time_period/first_time_period.tscn")
var current_scene: Node3D

############## UI #############

@onready var markdown_book: MarkDownBook = $UI/MarkdownBook
@onready var screen_fade: ScreenFade = $"Menus/screen fade"
@onready var worlds_container: Node3D = $world
@onready var settings_menu: SettingsMenu = $Menus/SettingsMenu
@onready var main_menu: MainMenu = $Menus/mainMenu
@onready var credits_menu: CreditsMenu = $Menus/Credits

#TODO good for debugging/testing, but should likely be removed eventually
@export var starting_day: int = 1
var current_day: int:
	set(value):
		markdown_book.set_day(value)
		current_day = value

############# LOCAL VARIABLES #############

var _served_all_npcs: bool = false

############# FUNCTIONS #############

func _ready() -> void:
	main_menu.start_button_pressed.connect(_on_main_menu_start_button_pressed)
	main_menu.settings_button_pressed.connect(_on_main_menu_settings_button_pressed)
	main_menu.credits_button_pressed.connect(_on_main_menu_credits_button_pressed)
	credits_menu.exit_pressed.connect(_on_menu_exit_pressed)
	settings_menu.exit_pressed.connect(_on_menu_exit_pressed)

	GlobalSignals.timeloop_initiated.connect(_on_timeloop_initiated)
	GlobalSignals.show_markdown_book.connect(_on_show_markdown_book)
	GlobalSignals.all_npcs_served.connect(_on_all_npcs_served)
	
	markdown_book.visible = false
	self.current_day = self.starting_day

########################################
## SIGNALS HANDLERS
########################################

############# BUTTONS HANDLERS #############

# use this function for every menu except the main_menu
# because when the main_menu exit pressed, the game must be closed
func _on_menu_exit_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_menus()
	main_menu.show()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_start_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_menus()
	
	_start_next_scene()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_settings_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_menus()
	settings_menu.show()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_credits_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_menus()
	credits_menu.show()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

############# GLOBAL SIGNALS HANDLERS #############

func _on_all_npcs_served() -> void:
	print("LOGGINGS game_tree.gd: _on_all_npcs_served called")
	_served_all_npcs = true

func _on_timeloop_initiated() -> void:
	print("LOGGING game_tree.gd: _on_timeloop_initiated called")
	if _served_all_npcs:
		if current_day >= 4 and markdown_book.compare_to_key(GlobalConstants.MARKDOWN_KEY):
			#TODO change current_scene
			current_day = 1
			markdown_book.reset_states()
			#TODO change to a new func to allow animation or smth
			_start_next_scene()
		current_day += 1
		await screen_fade.fade_out()
		_start_next_scene()
		await screen_fade.fade_in()

func _on_show_markdown_book() -> void:
	markdown_book.visible = true

# what is this for?
func _on_markdown_book_selction_confirmed() -> void:
	markdown_book.visible = false
	## here was ending the day after confirming choice
	#await screen_fade.fade_out()
	#_start_next_scene()
	#await screen_fade.fade_in()

########################################
## HELPERS
########################################

func _hide_menus() -> void:
	main_menu.hide()
	credits_menu.hide()
	settings_menu.hide()

func _start_next_scene() -> void:
	_served_all_npcs = false
	if current_scene:
		current_scene.queue_free()
	
	current_scene = first_time_period_packed_scene.instantiate()
	worlds_container.add_child(current_scene)
