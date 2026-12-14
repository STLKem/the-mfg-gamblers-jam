extends Node

class_name GameTree

############ WORLDS #############

@onready var worlds_container: Node3D = $world
const SCENE_PATHS: Array[String] = [
	"res://code/worlds/first_time_period/first_time_period.tscn",
	"res://code/worlds/second_time_period/second_time_period.tscn",
]
var current_scene: Node3D

var cinematic1: VideoStream = preload("res://assets/videos/Cinematic1_converted.ogv")
var cinematic2: VideoStream = preload("res://assets/videos/Cinematic2_converted.ogv")
var dialogue_after_cinematic1: VideoStream = preload("res://assets/videos/Dialogue_After_First_Cinematic_converted.ogv")

var dialogue_first_loop_60s: VideoStream = preload("res://assets/videos/Dialogue_First_Loop_60s_converted.ogv")
var dialogue_consecutive_loop_60s: VideoStream = preload("res://assets/videos/Dialogue_Consecutive_Loop_60s_converted.ogv")
var dialogue_player_wrong_60s: VideoStream = preload("res://assets/videos/Dialogue_Player_Wrong_60s_converted.ogv")
var dialogue_player_right_60s: VideoStream = preload("res://assets/videos/Dialogue_Player_Right_60s_converted.ogv")
var dialogue_after_time_travel_60s: VideoStream = preload("res://assets/videos/Dialogue_After_Timetravel_converted.ogv")

var dialogue_first_loop_raypunk: VideoStream = preload("res://assets/videos/Dialogue_First_Loop_raypunk_converted.ogv")
var dialogue_consecutive_loop_raypunk: VideoStream = preload("res://assets/videos/Dialogue_Consecutive_Loop_Raypunk_converted.ogv")
var dialogue_player_wrong_raypunk: VideoStream = preload("res://assets/videos/Dialogue_Player_Wrong_Rayunk_converted.ogv")

############# MENUS ##############

@onready var screen_fade: ScreenFade = $"Menus/screen fade"
@onready var pause_menu: PauseMenu = $Menus/PauseMenu
@onready var settings_menu: SettingsMenu = $Menus/SettingsMenu
@onready var main_menu: MainMenu = $Menus/mainMenu
@onready var credits_menu: CreditsMenu = $Menus/Credits

############## UI #############

@onready var markdown_book: MarkDownBook = $UI/MarkdownBook
@onready var monologue_ui: LinkedImages = $UI/Monologue
@onready var tutorial_ui: LinkedImages = $UI/Tutorial
@onready var reopen_booklet_button: TextureButton = $UI/BookletButton
@onready var how_to_play_button: TextureButton = $UI/HowToPlayButton
@onready var settings_button: TextureButton = $UI/SettingsButton
@onready var play_hud: PlayHud = $UI/PlayHud
@onready var hover_tooltip: HoverTooltip = $HoverTooltip

############# VIDEO PLAYERS ############

@onready var video_backdrop: ColorRect = $Videos/VideoBackdrop
@onready var video_player: HoldToSkipVideoPlayer = $Videos/VideoPlayer

#TODO good for debugging/testing, but should likely be removed eventually
@export var starting_day: int = 1
var current_day: int:
	set(value):
		current_day = clampi(value, 1, 4)
		markdown_book.set_day(current_day)

############# CONSTANTS ##############

const MARKDOWN_KEY_SIXTY_S: Array[Array] = [[1, 1, 1, 1],[ 0, 1, 1, 1],[1, 0, 1, 1],[1, 1, 1, 0]]
const MARKDOWN_KEY_FUTURE: Array[Array] = [[1, 1, 1, 0],[0, 1, 1, 1],[1, 0, 1, 1],[1, 1, 1, 1]]

############# LOCAL VARIABLES #############

var _served_all_npcs: bool = false
var _game_finished: bool = false
var _is_paused: bool = false
var _is_in_dialogue: bool = false
var _is_starting_game: bool = false
var _is_handling_timeloop: bool = false
var _tutorial_showed: bool = false
var _completed_loops: int = 0

var _current_linked_images_ui_index: int = 0
var _linked_images: Array[LinkedImages] = []

var _current_scene_index: int = 0
var _scenes: Array[PackedScene] = [null, null]

############# FUNCTIONS #############

func _ready() -> void:
	###### linked images
	# must be done here because godot hates us
	_linked_images = [tutorial_ui]
	
	process_mode = Node.PROCESS_MODE_ALWAYS
	worlds_container.process_mode = Node.PROCESS_MODE_PAUSABLE

	###### MENUS SIGNALS ######
	main_menu.start_button_pressed.connect(_on_main_menu_start_button_pressed)
	main_menu.settings_button_pressed.connect(_on_main_menu_settings_button_pressed)
	main_menu.credits_button_pressed.connect(_on_main_menu_credits_button_pressed)
	credits_menu.exit_pressed.connect(_on_menu_exit_pressed)
	credits_menu.video_finished.connect(_on_credits_video_finished)
	credits_menu.skip_pressed.connect(_on_credits_skip_pressed)
	settings_menu.exit_pressed.connect(_on_menu_exit_pressed)
	pause_menu.resume_button_pressed.connect(_resume_game)
	pause_menu.open_settings_button_pressed.connect(_on_pause_settings_button_pressed)
	pause_menu.quit_game_button_pressed.connect(_on_quit_game_button_pressed)
	how_to_play_button.pressed.connect(_on_how_to_play_button_pressed)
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
	GlobalSignals.npc_left_counter.connect(_on_npc_left_counter)
	if DialogueManager != null:
		DialogueManager.dialogue_started.connect(_on_dialogue_started)
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	
	markdown_book.hide_immediate()
	reopen_booklet_button.stop_notify()
	reopen_booklet_button.hide()
	self.current_day = self.starting_day
	refresh_pause_button()
	if not OS.has_feature("web"):
		_request_scene_preload(0)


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
		and not video_player.visible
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


func _on_how_to_play_button_pressed() -> void:
	if not _can_pause_game() or _is_paused or _is_in_dialogue:
		return
	tutorial_ui.reset()
	tutorial_ui.show()
	refresh_pause_button()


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
	how_to_play_button.hide()
	reopen_booklet_button.hide()
	play_hud.hide()
	hover_tooltip.set_enabled(false)


func refresh_pause_button() -> void:
	var can_play := _can_pause_game() and not _is_paused
	settings_button.visible = can_play
	how_to_play_button.visible = can_play and not _is_in_dialogue
	reopen_booklet_button.visible = can_play and not _is_in_dialogue
	play_hud.visible = can_play
	hover_tooltip.set_enabled(not video_player.visible and not credits_menu.visible)


func _on_dialogue_started(_resource: DialogueResource) -> void:
	_is_in_dialogue = true
	refresh_pause_button()


func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_is_in_dialogue = false
	refresh_pause_button()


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
	AudioManager.play(AudioManager.Sounds.main_menu)
	refresh_pause_button()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

func _on_main_menu_start_button_pressed() -> void:
	if _is_starting_game:
		return

	_reset_run_state()
	_is_starting_game = true

	screen_fade.fade_out(0.3)
	await screen_fade.fade_out_finished

	main_menu.hide()
	await AudioManager.stop(AudioManager.main_menu)

	var intro_started: bool = await _play_video(cinematic1)
	if intro_started:
		intro_started = await _play_video(dialogue_after_cinematic1)
	if not intro_started:
		_is_starting_game = false
		main_menu.show()
		AudioManager.play(AudioManager.Sounds.main_menu)
		screen_fade.fade_in(0.2)
		await screen_fade.fade_in_finished
		return

	_hide_uis()

	_reload_current_scene()
	await _warmup_scene_views()
	screen_fade.fade_in(0.2)
	await screen_fade.fade_in_finished
	_is_starting_game = false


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
	main_menu.hide()
	credits_menu.show()
	AudioManager.play(AudioManager.Sounds.main_menu)
	if not await credits_menu.play_video():
		_on_credits_skip_pressed()
	refresh_pause_button()
	screen_fade.fade_in(.2)
	await screen_fade.fade_in_finished

############# GLOBAL SIGNALS HANDLERS #############

func _on_npc_left_counter() -> void:
	if not _served_all_npcs:
		reopen_booklet_button.notify()

func _on_all_npcs_served() -> void:
	_served_all_npcs = true
	play_hud.set_waiting_for_timeloop(true)
	reopen_booklet_button.stop_notify()
	
	_hide_uis()
	markdown_book.open_book()
	refresh_pause_button()

func _on_timeloop_initiated() -> void:
	if _game_finished or _is_handling_timeloop or not _served_all_npcs:
		return
	
	var expected_key: Array[Array] = _get_expected_markdown_key()
	if expected_key.is_empty():
		push_error("No markdown answer key for scene index %d." % _current_scene_index)
		return
	
	_is_handling_timeloop = true
	var is_puzzle_solved: bool = markdown_book.compare_to_key(expected_key)
	if is_puzzle_solved:
		await _handle_scene_solved()
	else:
		await _restart_loop()
	_is_handling_timeloop = false


func _get_expected_markdown_key() -> Array[Array]:
	match _current_scene_index:
		0: return MARKDOWN_KEY_SIXTY_S
		1: return MARKDOWN_KEY_FUTURE
		_: return []


func _restart_loop() -> void:
	_completed_loops += 1
	current_day += 1

	await AudioManager.stop_current_music()

	var sequence_started: bool = false
	match _current_scene_index:
		0:
			sequence_started = await _play_restart_loop_videos_60s()
		1:
			sequence_started = await _play_restart_loop_videos_future()
		_:
			push_error("Cannot restart unknown scene index %d." % _current_scene_index)
			return

	if not sequence_started:
		return

	await screen_fade.fade_out()
	_reload_current_scene()
	await _warmup_scene_views()
	await screen_fade.fade_in()

func _play_restart_loop_videos_future() -> bool:
	if _completed_loops == 1:
		return await _play_video(dialogue_first_loop_raypunk)
	if _completed_loops <= 3:
		return await _play_video(dialogue_consecutive_loop_raypunk)
	if not await _play_video(dialogue_player_wrong_raypunk):
		return false
	return await _play_video(dialogue_consecutive_loop_raypunk)

func _play_restart_loop_videos_60s() -> bool:
	if _completed_loops == 1:
		return await _play_video(dialogue_first_loop_60s)
	if _completed_loops <= 3:
		return await _play_video(dialogue_consecutive_loop_60s)
	if not await _play_video(dialogue_player_wrong_60s):
		return false
	return await _play_video(dialogue_consecutive_loop_60s)


func _handle_scene_solved() -> void:
	match _current_scene_index:
		0:
			await AudioManager.stop_current_music()
			if not await _play_video(dialogue_player_right_60s):
				return
			await _advance_to_next_scene()
			await AudioManager.stop_current_music()
			var transition_dialogue_started: bool = await _play_video(dialogue_after_time_travel_60s)
			AudioManager.play(AudioManager.Sounds.background)
			screen_fade.fade_in(0.2)
			await screen_fade.fade_in_finished
			if not transition_dialogue_started:
				return
		1:
			await AudioManager.stop_current_music()
			if await _play_video(cinematic2):
				await _finish_game()


func _advance_to_next_scene() -> void:
	current_day = 1
	_completed_loops = 0
	markdown_book.reset_states()
	await screen_fade.fade_out()
	_start_next_scene()
	await _warmup_scene_views()


func _finish_game() -> void:
	_reset_run_state()
	_game_finished = true
	_hide_uis()
	main_menu.hide()
	credits_menu.show()
	await AudioManager.stop_current_music()
	AudioManager.restore_default_world_audio()
	AudioManager.play(AudioManager.Sounds.main_menu)
	if not await credits_menu.play_video():
		_on_credits_skip_pressed()
	screen_fade.fade_in(0.2)
	await screen_fade.fade_in_finished


func _on_credits_video_finished() -> void:
	if credits_menu.visible:
		AudioManager.play(AudioManager.Sounds.main_menu)


func _on_credits_skip_pressed() -> void:
	credits_menu.hide()
	main_menu.show()
	AudioManager.play(AudioManager.Sounds.main_menu)
	refresh_pause_button()


func _reset_run_state() -> void:
	if is_instance_valid(current_scene):
		if current_scene.get_parent() == worlds_container:
			worlds_container.remove_child(current_scene)
		current_scene.queue_free()
	current_scene = null

	_served_all_npcs = false
	_game_finished = false
	_is_paused = false
	_is_in_dialogue = false
	_is_starting_game = false
	_is_handling_timeloop = false
	_tutorial_showed = false
	_completed_loops = 0
	_current_linked_images_ui_index = 0
	_current_scene_index = 0
	current_day = starting_day

	get_tree().paused = false
	pause_menu.hide()
	settings_menu.hide()
	markdown_book.reset_states()
	markdown_book.hide_immediate()
	OrderManager.clear_order()
	NPCResource.clear_all_dialogue_history()
	reopen_booklet_button.stop_notify()
	reopen_booklet_button.hide()
	play_hud.reset_session_hints()
	play_hud.set_waiting_for_timeloop(false)
	monologue_ui.hide()
	for linked_images: LinkedImages in _linked_images:
		linked_images.reset()
		linked_images.hide()


func _on_markdown_book_selction_confirmed() -> void:
	await markdown_book.close_book()
	refresh_pause_button()

func _on_reopen_booklet_button_pressed() -> void:
	if not _can_pause_game() or _is_paused or _is_in_dialogue:
		return
	reopen_booklet_button.stop_notify()
	markdown_book.open_book()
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
	markdown_book.hide_immediate()
	reopen_booklet_button.stop_notify()
	reopen_booklet_button.hide()
	video_backdrop.hide()
	video_player.hide()

func _start_next_scene() -> void:
	_served_all_npcs = false
	play_hud.set_waiting_for_timeloop(false)
	reopen_booklet_button.stop_notify()
	reopen_booklet_button.hide()
	
	_current_scene_index += 1
	
	if current_scene:
		current_scene.queue_free()
	
	_load_scene(_current_scene_index)

func _reload_current_scene() -> void:
	_served_all_npcs = false
	play_hud.set_waiting_for_timeloop(false)
	reopen_booklet_button.stop_notify()
	reopen_booklet_button.hide()
	
	if current_scene:
		current_scene.queue_free()
	
	_load_scene(_current_scene_index)

func _load_scene(scene_index: int) -> void:
	if not _tutorial_showed:
		_try_show_next_linked_images()
		_tutorial_showed = true
	
	var instance: Node
	if scene_index >= SCENE_PATHS.size():
		instance = Node.new()
	else:
		var packed_scene := _get_scene_resource(scene_index)
		if packed_scene == null:
			printerr("Failed to load scene at index %d" % scene_index)
			return
		instance = packed_scene.instantiate()
		if not OS.has_feature("web") and scene_index + 1 < SCENE_PATHS.size():
			_request_scene_preload(scene_index + 1)
	
	if instance is Node3D:
		current_scene = instance
		worlds_container.add_child(current_scene)
		refresh_pause_button()
	else:
		printerr("great, you did something wrong, the scene instance must be Node3D")

func _request_scene_preload(scene_index: int) -> void:
	if scene_index < 0 or scene_index >= SCENE_PATHS.size():
		return
	if _scenes[scene_index] != null:
		return
	var path := SCENE_PATHS[scene_index]
	var status := ResourceLoader.load_threaded_get_status(path)
	if status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ResourceLoader.load_threaded_request(path, "PackedScene", false)


func _get_scene_resource(scene_index: int) -> PackedScene:
	if scene_index < 0 or scene_index >= SCENE_PATHS.size():
		return null
	if _scenes[scene_index] != null:
		return _scenes[scene_index]
	var path := SCENE_PATHS[scene_index]
	var status := ResourceLoader.load_threaded_get_status(path)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_scenes[scene_index] = ResourceLoader.load_threaded_get(path) as PackedScene
	elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_scenes[scene_index] = ResourceLoader.load_threaded_get(path) as PackedScene
	else:
		_scenes[scene_index] = ResourceLoader.load(path) as PackedScene
	return _scenes[scene_index]


func _warmup_scene_views() -> void:
	if current_scene == null:
		return

	var camera_movement := current_scene.get_node_or_null("CameraMovement") as CameraMovement
	if camera_movement == null or camera_movement.machine_marker == null:
		return

	var original_transform: Transform3D = camera_movement.global_transform
	var was_processing_input: bool = camera_movement.is_processing_unhandled_input()
	camera_movement.set_process_unhandled_input(false)

	# Render both views under the existing fade to warm up shaders and GPU resources.
	await RenderingServer.frame_post_draw
	camera_movement.global_transform = camera_movement.machine_marker.global_transform
	await RenderingServer.frame_post_draw
	camera_movement.global_transform = original_transform
	await RenderingServer.frame_post_draw

	camera_movement.set_process_unhandled_input(was_processing_input)

func _play_video(video: VideoStream) -> bool:
	if video == null:
		push_error("Cannot play a missing video stream.")
		return false

	video_player.stop()
	video_player.stream = video
	video_player.paused = false
	video_backdrop.show()
	video_player.show()
	refresh_pause_button()
	video_player.play()

	# Let the first video frame decode before revealing the screen
	await get_tree().process_frame
	if not video_player.is_playing():
		push_error("VideoStreamPlayer failed to start: %s" % video.resource_path)
		video_player.hide()
		video_backdrop.hide()
		return false
	for _i in range(10):
		if video_player.get_video_texture() != null:
			break
		await get_tree().process_frame
	await get_tree().process_frame
	print("Started video: %s" % video.resource_path)
	video_player.paused = true

	screen_fade.fade_in(0.2)
	await screen_fade.fade_in_finished

	video_player.paused = false
	await video_player.playback_ended

	screen_fade.fade_out(0.2)
	await screen_fade.fade_out_finished
	video_player.hide()
	video_backdrop.hide()
	refresh_pause_button()
	return true


func _try_show_next_linked_images() -> void:
	for i in _linked_images:
		print(i)
		i.hide()
	
	print(1)
	if _current_linked_images_ui_index >= _linked_images.size():
		refresh_pause_button()
		return
	
	print(1)
	_linked_images[_current_linked_images_ui_index].show()
	print("showing ", _current_linked_images_ui_index)
	_current_linked_images_ui_index += 1
	refresh_pause_button()
