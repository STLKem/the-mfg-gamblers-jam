class_name TrialNpc
extends Node3D

signal left_counter

const SERVE_CORRECT_CUE := "serve_correct"
const SERVE_WRONG_CUE := "serve_wrong"
const TOO_SLOW_CUE := "too_slow"
const START_CUE := "start"

@export var dialogue_resource: DialogueResource
@export var drink_menu: PackedStringArray = PackedStringArray([
	"espresso",
	"latte",
	"cappuccino-caramel",
	"americano-caramel",
	"mocha",
	"latte-caramel",
])
@export var patience_seconds: float = 15.0

@onready var _click_body: StaticBody3D = $ClickBody

var ordered_drink: String = ""
var _has_ordered: bool = false
var _is_resolving: bool = false
var _is_in_dialogue: bool = false
var _patience_remaining: float = 0.0
var _patience_running: bool = false


func _ready() -> void:
	add_to_group("trial_npc")
	if dialogue_resource == null:
		dialogue_resource = load("res://resources/dialogue_resources/trial_npc_order.dialogue") as DialogueResource
	_click_body.input_event.connect(_on_click_body_input_event)
	if DialogueManager != null:
		DialogueManager.dialogue_started.connect(_on_dialogue_started)
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _process(delta: float) -> void:
	if not _patience_running or _is_in_dialogue or _is_resolving:
		return
	if _patience_remaining <= 0.0:
		return

	_patience_remaining = maxf(_patience_remaining - delta, 0.0)
	var ratio := _patience_remaining / patience_seconds if patience_seconds > 0.0 else 0.0
	GlobalSignals.patience_updated.emit(ratio)

	if _patience_remaining <= 0.0:
		_on_patience_expired()


# Called from dialogue when the NPC orders.
func place_order() -> void:
	if drink_menu.is_empty():
		ordered_drink = "espresso"
	else:
		ordered_drink = drink_menu[randi() % drink_menu.size()]

	_has_ordered = true
	CoffeeManager.set_coffee_needed(ordered_drink)
	_start_patience()
	GlobalSignals.order_placed.emit(ordered_drink)


# Used in dialogue text: {{get_ordered_drink()}}
func get_ordered_drink() -> String:
	return ordered_drink


func is_order_correct() -> bool:
	return CoffeeManager.is_order_correct()


# Called from dialogue when the NPC leaves.
func on_leave() -> void:
	_patience_running = false
	_is_resolving = true
	CoffeeManager.clear_order()
	GlobalSignals.patience_updated.emit(0.0)


# Give the current coffee to this NPC (temp button for now).
func try_serve_current_coffee() -> bool:
	if not _has_ordered or _is_resolving or _is_in_dialogue:
		return false
	if CoffeeManager.coffee_current.is_empty():
		return false

	_patience_running = false
	_is_resolving = true

	var success := CoffeeManager.is_order_correct()
	GlobalSignals.order_resolved.emit(success)
	CoffeeManager.clear_coffee_current()

	if success:
		_start_dialogue(SERVE_CORRECT_CUE)
	else:
		_start_dialogue(SERVE_WRONG_CUE)
	return true


# Hook for drag and drop later. DropZone is already on the scene.
func receive_dropped_coffee(_recipe: String) -> void:
	try_serve_current_coffee()


func _start_patience() -> void:
	_patience_remaining = patience_seconds
	_patience_running = true
	GlobalSignals.patience_updated.emit(1.0)


func _on_patience_expired() -> void:
	if _is_resolving or not _has_ordered:
		return

	_patience_running = false
	_is_resolving = true
	GlobalSignals.order_timed_out.emit()
	GlobalSignals.patience_updated.emit(0.0)

	var camera := _find_camera_movement()
	if camera != null:
		camera.force_set_angle(CameraMovement.Angle.FRONT)

	_start_dialogue(TOO_SLOW_CUE)


func _on_click_body_input_event(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if _is_resolving or _is_in_dialogue or _has_ordered:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			_start_dialogue(START_CUE)
			get_viewport().set_input_as_handled()


func _start_dialogue(cue: String) -> void:
	if dialogue_resource == null:
		push_warning("TrialNpc has no dialogue_resource")
		return
	DialogueManager.show_dialogue_balloon(dialogue_resource, cue, [self])


func _on_dialogue_started(_resource: DialogueResource) -> void:
	_is_in_dialogue = true


func _on_dialogue_ended(resource: DialogueResource) -> void:
	_is_in_dialogue = false
	if resource != dialogue_resource or not _is_resolving:
		return

	left_counter.emit()
	GlobalSignals.request_next_npc.emit()
	queue_free()


func _find_camera_movement() -> CameraMovement:
	return get_tree().get_first_node_in_group("camera_movement") as CameraMovement
