class_name CustomerNPC
extends Node3D

signal left_counter

const SERVE_CORRECT_CUE := "order_correct"
const SERVE_WRONG_CUE := "order_incorrect"
const TOO_SLOW_CUE := "too_slow"
const START_CUE := "start"

@export var dialogue_resource: DialogueResource
@export var drink_menu: PackedStringArray = PackedStringArray([
	"hot-espresso",
	"room-latte",
	"hot-cappuccino-caramel",
	"cold-americano",
	"hot-mocha",
	"room-latte-caramel",
	"hot-macchiato",
	"cold-espresso-vanilla",
])
@export var patience_seconds: float = 45.0

@onready var _click_body: StaticBody3D = $ClickBody
@onready var _drop_zone: Area3D = $DropZone

var ordered_drink: String = ""
var _has_ordered: bool = false
var _is_resolving: bool = false
var _is_in_dialogue: bool = false
var _patience_remaining: float = 0.0
var _patience_running: bool = false


func _ready() -> void:
	add_to_group("customer_npc")
	if dialogue_resource == null:
		# dialogue_resource = load("res://resources/dialogue_resources/trial_npc_order.dialogue") as DialogueResource
		dialogue_resource = load("res://resources/dialogue_resources/GPT_dialogue/GPT.dialogue") as DialogueResource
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


func place_order() -> void:
	if drink_menu.is_empty():
		ordered_drink = "hot-espresso"
	else:
		ordered_drink = drink_menu[randi() % drink_menu.size()]
	
	print("LOGGING customer_npc: place_order order_drink: ", ordered_drink)
	
	_has_ordered = true
	CoffeeManager.set_coffee_needed(ordered_drink)
	_start_patience()
	GlobalSignals.order_placed.emit(ordered_drink)


func get_ordered_drink() -> String:
	return ordered_drink


func is_order_correct() -> bool:
	return CoffeeManager.is_order_correct()


func on_leave() -> void:
	_patience_running = false
	_is_resolving = true
	CoffeeManager.clear_order()
	GlobalSignals.patience_updated.emit(0.0)


func try_serve_cup(cup: CoffeeCup) -> bool:

	if cup == null:
		return false

	print("LOGGING customer_npc.gd: cup ", [cup.brew_base, cup.brew_temp, cup.brew_topping])
	print(_has_ordered, " ", _is_resolving, " ", _is_in_dialogue)
	if cup == null or not _has_ordered or _is_resolving or _is_in_dialogue:
		return false
	
	var recipe := cup.get_recipe()
	if recipe.is_empty():
		return false

	CoffeeManager.set_from_cup(cup.brew_temp, cup.brew_base, cup.brew_topping)

	_patience_running = false
	_is_resolving = true
	
	# we have self.is_oder_complete, why then calling it from CoffeeManager?
	var success := CoffeeManager.is_order_correct()
	GlobalSignals.order_resolved.emit(success)
	CoffeeManager.clear_coffee_current()
	GlobalSignals.cup_consumed.emit()
	print("LOGGING customer_npc: cup_consumed emitted")
	cup.queue_free()

	if success:
		_start_dialogue(SERVE_CORRECT_CUE)
	else:
		_start_dialogue(SERVE_WRONG_CUE)
	return true


func receive_dropped_coffee(_recipe: String) -> void:
	pass


func is_drop_near(cup: CoffeeCup, max_distance: float = 1.0) -> bool:
	if cup == null or _drop_zone == null:
		return false
	return cup.global_position.distance_to(_drop_zone.global_position) <= max_distance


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
		push_warning("CustomerNpc has no dialogue_resource")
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
