extends Node

class_name GameTree

############ WORLDS #############

@onready var worlds_container: Node3D = $world
var first_time_period_packed_scene: PackedScene = preload("res://code/worlds/first_time_period/first_time_period.tscn")
var second_time_period_packed_scene: PackedScene = preload("res://code/worlds/second_time_period/second_time_period.tscn")
var current_scene: Node3D

############# MENUS ##############

@onready var screen_fade: ScreenFade = $"Menus/screen fade"
@onready var pause_menu: PauseMenu = $Menus/PauseMenu
@onready var settings_menu: SettingsMenu = $Menus/SettingsMenu
@onready var main_menu: MainMenu = $Menus/mainMenu
@onready var credits_menu: CreditsMenu = $Menus/Credits

############## UI #############

@onready var markdown_book: MarkDownBook = $UI/MarkdownBook
@onready var monologue_ui: LinkedImages = $UI/Monologue
@onready var tutorial_ui: LinkedImages = $UI/Tuorial
@onready var reopen_booklet_button: TextureButton = $UI/BookletButton
@onready var settings_button: TextureButton = $UI/SettingsButton

#TODO good for debugging/testing, but should likely be removed eventually
@export var starting_day: int = 1
var current_day: int:
	set(value):
		markdown_book.set_day(value)
		current_day = value

############# CONSTANTS ##############

const MARKDOWN_KEY_SIXTY_S: Array[Array] = [[1, 1, 1, 1],[ 0, 1, 1, 1],[1, 0, 1, 1],[1, 1, 1, 0]]
const MARKDOWN_KEY_FUTURE: Array[Array] = [[1, 1, 1, 0],[0, 1, 1, 1],[1, 0, 1, 1],[1, 1, 1, 1]]

############# LOCAL VARIABLES #############

var _served_all_npcs: bool = false
var _game_finished: bool = false
var _is_paused: bool = false

var _current_linked_images_ui_index: int = 0
var _linked_images: Array[LinkedImages]

var _current_scene_index: int = 0
var _scenes: Array[PackedScene] = [
	first_time_period_packed_scene,
	second_time_period_packed_scene,
]

############# FUNCTIONS #############

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	worlds_container.process_mode = Node.PROCESS_MODE_PAUSABLE

	###### MENUS SIGNALS ######
	main_menu.start_button_pressed.connect(_on_main_menu_start_button_pressed)
	main_menu.settings_button_pressed.connect(_on_main_menu_settings_button_pressed)
	main_menu.credits_button_pressed.connect(_on_main_menu_credits_button_pressed)
	credits_menu.exit_pressed.connect(_on_menu_exit_pressed)
	settings_menu.exit_pressed.connect(_on_menu_exit_pressed)
	pause_menu.resume_button_pressed.connect(_resume_game)
	pause_menu.open_settings_button_pressed.connect(_on_pause_settings_button_pressed)
	pause_menu.quit_game_button_pressed.connect(_on_quit_game_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	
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
	refresh_pause_button()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return

	if _is_paused:
		if settings_menu.visible:
			return_to_pause_menu()
		else:
			_resume_game()
	elif _can_pause_game():
		_pause_game()
	else:
		return

	get_viewport().set_input_as_handled()


func _can_pause_game() -> bool:
	var has_active_world := false
	for child in worlds_container.get_children():
		if child is Node3D:
			has_active_world = true
			break

	return (
		has_active_world
		and not main_menu.visible
		and not settings_menu.visible
		and not credits_menu.visible
		and not markdown_book.visible
		and not monologue_ui.visible
		and not tutorial_ui.visible
	)


func _pause_game() -> void:
	_is_paused = true
	pause_menu.show()
	get_tree().paused = true
	refresh_pause_button()


func _resume_game() -> void:
	pause_menu.hide()
	settings_menu.hide()
	_is_paused = false
	get_tree().paused = false
	refresh_pause_button()


func _on_pause_settings_button_pressed() -> void:
	pause_menu.hide()
	settings_menu.show()
	refresh_pause_button()


func _on_settings_button_pressed() -> void:
	if _can_pause_game():
		_pause_game()


func _on_quit_game_button_pressed() -> void:
	get_tree().quit()


func return_to_pause_menu() -> void:
	if not _is_paused:
		return

	settings_menu.hide()
	pause_menu.show()
	refresh_pause_button()


func hide_pause_menu() -> void:
	pause_menu.hide()
	refresh_pause_button()


func hide_pause_button() -> void:
	settings_button.hide()


func refresh_pause_button() -> void:
	settings_button.visible = (
		_can_pause_game()
		and not _is_paused
		and not reopen_booklet_button.visible
	)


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
	if _is_paused:
		return_to_pause_menu()
		return

	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_uis()
	main_menu.show()
	refresh_pause_button()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_start_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_uis()
	_reload_current_scene()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_settings_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_uis()
	settings_menu.show()
	refresh_pause_button()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_credits_button_pressed() -> void:
	screen_fade.fade_out(.2)
	await screen_fade.fade_out_finished
	_hide_uis()
	credits_menu.show()
	refresh_pause_button()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

############# GLOBAL SIGNALS HANDLERS #############

func _on_all_npcs_served() -> void:
	_served_all_npcs = true
	
	_hide_uis()
	markdown_book.show()
	refresh_pause_button()

func _on_timeloop_initiated() -> void:
	if _game_finished or not _served_all_npcs:
		return
	
	var markdown_key: Array[Array]
	match _current_scene_index:
		0:
			markdown_key = MARKDOWN_KEY_SIXTY_S
		1:
			markdown_key = MARKDOWN_KEY_FUTURE
		_:
			return

	if not markdown_book.compare_to_key(markdown_key):
		current_day += 1
		await screen_fade.fade_out()
		_reload_current_scene()
		await screen_fade.fade_in()
		return

	match _current_scene_index:
		0:
			current_day = 1
			markdown_book.reset_states()
			await screen_fade.fade_out()
			_start_next_scene()
			await screen_fade.fade_in()
		1:
			_game_finished = true
			print("game finished")
			# TODO: Finish this SHIT game
	


# what is this for?
func _on_markdown_book_selction_confirmed() -> void:
	markdown_book.hide()
	if _served_all_npcs:
		reopen_booklet_button.show_button()
	refresh_pause_button()

func _on_reopen_booklet_button_pressed() -> void:
	reopen_booklet_button.hide_button()
	markdown_book.show()
	refresh_pause_button()

########################################
## HELPERS
########################################

func _hide_uis() -> void:
	main_menu.hide()
	credits_menu.hide()
	settings_menu.hide()
	hide_pause_menu()
	hide_pause_button()
	markdown_book.hide()
	reopen_booklet_button.hide_button()

func _start_next_scene() -> void:
	_served_all_npcs = false
	reopen_booklet_button.hide_button()
	
	_current_scene_index += 1
	
	if current_scene:
		current_scene.queue_free()
	
	var instance: Node
	instance = _scenes.get(_current_scene_index).instantiate()
	
	if instance is Node3D:
		current_scene = instance
		worlds_container.add_child(current_scene)
		refresh_pause_button()
	else:
		printerr("great, you did something wrong, the scene instance must be Node3D")

func _reload_current_scene() -> void:
	_served_all_npcs = false
	reopen_booklet_button.hide_button()
	
	if current_scene:
		current_scene.queue_free()
	
	var instance: Node
	if _current_scene_index >= _scenes.size():
		instance = Node.new()
	else:
		instance = _scenes.get(_current_scene_index).instantiate()
	
	if instance is Node3D:
		current_scene = instance
		worlds_container.add_child(current_scene)
		refresh_pause_button()
	else:
		printerr("great, you did something wrong, the scene instance must be Node3D")

func _try_show_next_linked_images() -> void:
	for i in _linked_images:
		i.hide()
	
	if _current_linked_images_ui_index >= _linked_images.size():
		refresh_pause_button()
		return
	
	_linked_images[_current_linked_images_ui_index].show()
	_current_linked_images_ui_index += 1
	refresh_pause_button()
