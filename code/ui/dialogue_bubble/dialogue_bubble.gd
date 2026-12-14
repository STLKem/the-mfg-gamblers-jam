extends CanvasLayer
## A basic dialogue balloon for use with Dialogue Manager.


## The dialogue resource
@export var dialogue_resource: DialogueResource

## Start from a given cue when using balloon as a [Node] in a scene.
@export var start_from_cue: String = ""

## If running as a [Node] in a scene then auto start the dialogue.
@export var auto_start: bool = false

## If all other input is blocked as long as dialogue is shown.
@export var will_block_other_input: bool = true

## The action to use for advancing the dialogue
@export var next_action: StringName = &"ui_accept"

## The action to use to skip typing the dialogue
@export var skip_action: StringName = &"ui_cancel"

## A sound player for voice lines (if they exist).
@onready var audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer

# This was added by des
## The container where the bubble appears
@onready var cute_panel_container: MarginContainer = %CutePanelContainer

# also this
var cute_lil_snap_object: Node3D

## Temporary game states
var temporary_game_states: Array = []

## See if we are waiting for the player
var is_waiting_for_input: bool = false

## See if we are running a long mutation and should hide the balloon
var will_hide_balloon: bool = false

## A dictionary to store any ephemeral variables
var locals: Dictionary = {}

var _locale: String = TranslationServer.get_locale()
var _active_npc: CustomerNPC = null
var _active_first_round_id: String = ""
var _picked_second_round_in_session: bool = false

## The current line
var dialogue_line: DialogueLine:
	set(value):
		if value:
			dialogue_line = value
			apply_dialogue_line()
		else:
			# The dialogue has finished so close the balloon
			if is_instance_valid(balloon) and balloon.has_focus():
				balloon.release_focus()
			if owner == null:
				queue_free()
			else:
				hide()
	get:
		return dialogue_line

## A cooldown timer for delaying the balloon hide when encountering a mutation.
var mutation_cooldown: Timer = Timer.new()

## The base balloon anchor
@onready var balloon: Control = %Balloon

## The label showing the name of the currently speaking character
@onready var character_label: RichTextLabel = %CharacterLabel

## The label showing the currently spoken dialogue
@onready var dialogue_label: DialogueLabel = %DialogueLabel

## The menu of responses
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu

## Indicator to show that player can progress dialogue.
@onready var progress: Polygon2D = %Progress


func _ready() -> void:
	add_to_group("dialogue_balloon")
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var response_layer := get_node_or_null("Control") as Control
	if response_layer != null:
		response_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	balloon.hide()
	Engine.get_singleton("DialogueManager").mutated.connect(_on_mutated)

	# If the responses menu doesn't have a next action set, use this one
	if responses_menu.next_action.is_empty():
		responses_menu.next_action = next_action

	mutation_cooldown.timeout.connect(_on_mutation_cooldown_timeout)
	add_child(mutation_cooldown)

	if auto_start:
		if not is_instance_valid(dialogue_resource):
			assert(false, DMConstants.get_error_message(DMConstants.ERR_MISSING_RESOURCE_FOR_AUTOSTART))
		start()
	
	# my code (des)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)



func _process(_delta: float) -> void:
	if is_instance_valid(dialogue_line):
		progress.visible = not dialogue_label.is_typing and dialogue_line.responses.size() == 0 and not dialogue_line.has_tag("voice")
	
	# pretty shit idea to do this here, but there is no other place
	# i will make a TODO: make it more optimized
	# this is for future
	if cute_lil_snap_object != null:
		var world_pos_3d: Vector3 = cute_lil_snap_object.global_position
		var camera: Camera3D = get_viewport().get_camera_3d()
		if camera and not camera.is_position_behind(world_pos_3d):
			var screen_pos: Vector2 = camera.unproject_position(world_pos_3d)
			cute_panel_container.global_position = screen_pos - Vector2(-cute_panel_container.size.x / 5, cute_panel_container.size.y)


func input(_event: InputEvent) -> void:
	if get_tree().paused:
		return
	# Only the balloon is allowed to handle input while it's showing
	if will_block_other_input:
		#get_viewport().set_input_as_handled()
		_on_balloon_gui_input(_event)


func _notification(what: int) -> void:
	## Detect a change of locale and update the current dialogue line to show the new language
	if what == NOTIFICATION_TRANSLATION_CHANGED and _locale != TranslationServer.get_locale() and is_instance_valid(dialogue_label):
		_locale = TranslationServer.get_locale()
		var visible_ratio: float = dialogue_label.visible_ratio
		await dialogue_line.refresh()
		if visible_ratio < 1:
			dialogue_label.skip_typing()


## Start some dialogue
func start(with_dialogue_resource: DialogueResource = null, cue: String = "", extra_game_states: Array = []) -> void:
	### THIS IS PRETTY RISKY, but it should be okay as we use only the main node
	### THIS IS MY CODE (des)
	
	_active_npc = null
	_active_first_round_id = ""
	_picked_second_round_in_session = false
	if extra_game_states.size() != 0:
		if extra_game_states[0] is Node3D:
			cute_lil_snap_object = extra_game_states[0]
		if extra_game_states[0] is CustomerNPC:
			_active_npc = extra_game_states[0] as CustomerNPC
	
	### THIS CODE IS AUTOGENERATED
	
	temporary_game_states = [self] + extra_game_states
	is_waiting_for_input = false
	if is_instance_valid(with_dialogue_resource):
		dialogue_resource = with_dialogue_resource
	if not cue.is_empty():
		start_from_cue = cue
	dialogue_line = await dialogue_resource.get_next_dialogue_line(start_from_cue, temporary_game_states)
	if is_instance_valid(dialogue_line):
		show()


## Apply any changes to the balloon given a new [DialogueLine].
func apply_dialogue_line() -> void:
	mutation_cooldown.stop()

	progress.hide()
	is_waiting_for_input = false
	balloon.focus_mode = Control.FOCUS_ALL
	balloon.mouse_filter = Control.MOUSE_FILTER_STOP
	balloon.grab_focus()

	character_label.visible = not dialogue_line.character.is_empty()
	character_label.text = tr(dialogue_line.character, "dialogue")

	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line

	responses_menu.hide()
	var round_kind := _current_round_kind(dialogue_line.responses)
	responses_menu.responses = dialogue_line.responses
	_mark_visited_buttons(round_kind)

	# Show our balloon
	balloon.show()
	will_hide_balloon = false

	dialogue_label.show()
	if not dialogue_line.text.is_empty():
		dialogue_label.type_out()
		await dialogue_label.finished_typing

	# Wait for next line
	if dialogue_line.has_tag("voice"):
		audio_stream_player.stream = load(dialogue_line.get_tag_value("voice"))
		audio_stream_player.play()
		await audio_stream_player.finished
		next(dialogue_line.next_id)
	elif dialogue_line.responses.size() > 0:
		balloon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		balloon.focus_mode = Control.FOCUS_NONE
		responses_menu.show()
		responses_menu.focus_first_item()
	elif dialogue_line.time != "":
		var time: float = dialogue_line.text.length() * 0.02 if dialogue_line.time == "auto" else dialogue_line.time.to_float()
		await get_tree().create_timer(time).timeout
		next(dialogue_line.next_id)
	else:
		is_waiting_for_input = true
		balloon.focus_mode = Control.FOCUS_ALL
		balloon.grab_focus()


## Go to the next line
func next(next_id: String) -> void:
	is_waiting_for_input = false
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


#region Signals

# this is my code (des)
func _on_dialogue_ended(..._args: Array[Variant]) -> void:
	cute_lil_snap_object = null

func _on_mutation_cooldown_timeout() -> void:
	if will_hide_balloon:
		will_hide_balloon = false
		balloon.hide()


func _on_mutated(mutation: Dictionary) -> void:
	if not mutation.is_inline:
		is_waiting_for_input = false
		will_hide_balloon = true
		mutation_cooldown.start(0.1)


func _on_balloon_gui_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	# See if we need to skip typing of the dialogue
	if dialogue_label.is_typing:
		var skip: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
		
		if skip:
			get_viewport().set_input_as_handled()
			dialogue_label.skip_typing()
			return

	if not is_waiting_for_input: return
	if dialogue_line.responses.size() > 0: return

	# When there are no response options the balloon itself is the clickable thing
	get_viewport().set_input_as_handled()

	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		next(dialogue_line.next_id)
	elif event.is_action_pressed(next_action) and get_viewport().gui_get_focus_owner() == balloon:
		next(dialogue_line.next_id)


func _on_responses_menu_response_selected(response: DialogueResponse) -> void:
	if get_tree().paused:
		return
	var npc_res := _get_npc_resource()
	if npc_res != null:
		var opt_id := str(response.id)
		if _active_first_round_id.is_empty() and dialogue_line.responses.size() == 3:
			_active_first_round_id = opt_id
		elif not _active_first_round_id.is_empty() and not _picked_second_round_in_session:
			npc_res.mark_dialogue_visited(opt_id)
			_picked_second_round_in_session = true
			var all_visited := true
			for r: Variant in dialogue_line.responses:
				if not npc_res.is_dialogue_visited(str(r.id)):
					all_visited = false
					break
			if all_visited:
				npc_res.mark_dialogue_exhausted(_active_first_round_id)
	next(response.next_id)


func _get_npc_resource() -> NPCResource:
	if _active_npc != null and is_instance_valid(_active_npc):
		return _active_npc.cute_npc_resouce
	return null


func _current_round_kind(responses: Array) -> int:
	if responses.is_empty() or _get_npc_resource() == null:
		return 0
	if _active_first_round_id.is_empty() and responses.size() == 3:
		return 1
	if not _active_first_round_id.is_empty() and not _picked_second_round_in_session:
		return 2
	return 0


func _mark_visited_buttons(round_kind: int) -> void:
	if round_kind == 0:
		return
	var npc_res := _get_npc_resource()
	if npc_res == null:
		return
	for child in responses_menu.get_children():
		if not (child is Button) or not child.has_meta("response"):
			continue
		var btn := child as Button
		var opt_id := str(btn.get_meta("response").id)
		var is_done := npc_res.is_dialogue_exhausted(opt_id) if round_kind == 1 else npc_res.is_dialogue_visited(opt_id)
		if is_done:
			btn.text = "%s (Visited)" % btn.text
			btn.add_theme_color_override("font_color", Color(0.75, 0.72, 0.55, 0.9))
			btn.add_theme_color_override("font_hover_color", Color(0.88, 0.84, 0.65, 1.0))
			btn.add_theme_color_override("font_focus_color", Color(0.88, 0.84, 0.65, 1.0))
			btn.modulate = Color(0.75, 0.75, 0.75, 0.88)


#endregion
