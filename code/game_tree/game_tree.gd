extends Node

class_name GameTree

############ WORLDS #############

@onready var worlds_container: Node3D = $world
var first_time_period_packed_scene: PackedScene = preload("res://code/worlds/first_time_period/first_time_period.tscn")
var current_scene: Node3D

############# MENUS ##############

@onready var screen_fade: ScreenFade = $"Menus/screen fade"
@onready var settings_menu: SettingsMenu = $Menus/SettingsMenu
@onready var main_menu: MainMenu = $Menus/mainMenu
@onready var credits_menu: CreditsMenu = $Menus/Credits

############## UI #############

@onready var markdown_book: MarkDownBook = $UI/MarkdownBook
@onready var monologue_ui: LinkedImages = $UI/Monologue
@onready var tutorial_ui: LinkedImages = $UI/Tuorial
@onready var reopen_booklet_button: TextureButton = $UI/BookletButton

#TODO good for debugging/testing, but should likely be removed eventually
@export var starting_day: int = 1
var current_day: int:
	set(value):
		markdown_book.set_day(value)
		current_day = value

############# LOCAL VARIABLES #############

var _served_all_npcs: bool = false

var _current_linked_images_ui_index: int = 0
var _linked_images: Array[LinkedImages]

############# FUNCTIONS #############

func _ready() -> void:
	###### MENUS SIGNALS ######
	main_menu.start_button_pressed.connect(_on_main_menu_start_button_pressed)
	main_menu.settings_button_pressed.connect(_on_main_menu_settings_button_pressed)
	main_menu.credits_button_pressed.connect(_on_main_menu_credits_button_pressed)
	credits_menu.exit_pressed.connect(_on_menu_exit_pressed)
	settings_menu.exit_pressed.connect(_on_menu_exit_pressed)
	
	###### UI SIGNALS ######
	
	monologue_ui.all_images_shown.connect(_on_all_images_shown)
	tutorial_ui.all_images_shown.connect(_on_all_images_shown)
	
	###### OTHER UI SIGNALS ######
	markdown_book.selction_confirmed.connect(_on_markdown_book_selction_confirmed)
	reopen_booklet_button.pressed.connect(_on_reopen_booklet_button_pressed)

	##### OTHER SIGNALS #####
	GlobalSignals.timeloop_initiated.connect(_on_timeloop_initiated)
	GlobalSignals.all_npcs_served.connect(_on_all_npcs_served)
	
	markdown_book.visible = false
	reopen_booklet_button.hide()
	reopen_booklet_button.hide_button()
	_linked_images = [monologue_ui, tutorial_ui]
	self.current_day = self.starting_day

########################################
## SIGNALS HANDLERS
########################################

############# UI SIGNALS ##############
# those that aren't buttons i guess

func _on_all_images_shown() -> void:
	_try_show_next_linked_images()

############# BUTTONS HANDLERS #############

# use this function for every menu except the main_menu
# because when the main_menu exit pressed, the game must be closed
func _on_menu_exit_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_uis()
	main_menu.show()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_start_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_uis()
	_start_next_scene()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_settings_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_uis()
	settings_menu.show()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_credits_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_uis()
	credits_menu.show()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

############# GLOBAL SIGNALS HANDLERS #############

func _on_all_npcs_served() -> void:
	_served_all_npcs = true
	
	_hide_uis()
	markdown_book.show()

func _on_timeloop_initiated() -> void:
	if _served_all_npcs:
		if current_day >= 4 and markdown_book.compare_to_key(GlobalConstants.MARKDOWN_KEY):
			#TODO change current_scene
			current_day = 1
			markdown_book.reset_states()
			#TODO change to a new func to allow animation or smth
			GlobalConstants.CURRENT_TIME_PERIOD = GlobalConstants.TimePeriod.FUTURE
			_start_next_scene()
		current_day += 1
		await screen_fade.fade_out()
		_start_next_scene()
		await screen_fade.fade_in()


# what is this for?
func _on_markdown_book_selction_confirmed() -> void:
	markdown_book.hide()
	if _served_all_npcs:
		reopen_booklet_button.show_button()

func _on_reopen_booklet_button_pressed() -> void:
	reopen_booklet_button.hide_button()
	markdown_book.show()

########################################
## HELPERS
########################################

func _hide_uis() -> void:
	main_menu.hide()
	credits_menu.hide()
	settings_menu.hide()
	markdown_book.hide()
	reopen_booklet_button.hide_button()

func _start_next_scene() -> void:
	_served_all_npcs = false
	reopen_booklet_button.hide_button()
	if current_scene:
		current_scene.queue_free()
	
	var instance: Node = first_time_period_packed_scene.instantiate()
	if instance is Node3D:
		current_scene = instance
		worlds_container.add_child(current_scene)

func _try_show_next_linked_images() -> void:
	for i in _linked_images:
		i.hide()
	
	if _current_linked_images_ui_index >= _linked_images.size():
		return
	
	_linked_images[_current_linked_images_ui_index].show()
	_current_linked_images_ui_index += 1
