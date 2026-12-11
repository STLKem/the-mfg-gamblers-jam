class_name CustomerNPC
extends Node3D

signal left_counter

const SERVE_CORRECT_CUE := "order_correct"
const SERVE_WRONG_CUE := "order_incorrect"
const TOO_SLOW_CUE := "too_slow"
const START_CUE := "start"

@export var dialogue_resource: DialogueResource
@export var patience_seconds: float = 45.0
@export var time_period: NPCResource.TimePeriod = NPCResource.TimePeriod.SIXTY_S

@onready var _click_body: StaticBody3D = $ClickBody
@onready var _drop_zone: Area3D = $DropZone
@onready var _sprite: Sprite3D = $Sprite3D

var ordered_drink: String = ""
var _has_ordered: bool = false
var _is_resolving: bool = false
var _is_in_dialogue: bool = false
var _patience_remaining: float = 0.0
var _patience_running: bool = false
var _queue_active: bool = true


func _ready() -> void:
	add_to_group("customer_npc")
	_click_body.input_event.connect(_on_click_body_input_event)
	if DialogueManager != null:
		DialogueManager.dialogue_started.connect(_on_dialogue_started)
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func apply_npc_resource(npc_resource: NPCResource) -> void:
	if npc_resource == null:
		push_warning("CustomerNPC.apply_npc_resource: resource is null")
		return

	dialogue_resource = npc_resource.dialogue_resource
	patience_seconds = npc_resource.patience_seconds
	time_period = npc_resource.time_period
	if npc_resource.sprite != null and _sprite != null:
		_sprite.texture = npc_resource.sprite


func set_queue_active(active: bool) -> void:
	_queue_active = active
	if _click_body != null:
		_click_body.input_ray_pickable = active
	if _sprite != null:
		_sprite.modulate.a = 1.0 if active else 0.65


func is_queue_active() -> bool:
	return _queue_active


func _process(delta: float) -> void:
	if not _queue_active or not _patience_running or _is_in_dialogue or _is_resolving:
		return
	if _patience_remaining <= 0.0:
		return

	_patience_remaining = maxf(_patience_remaining - delta, 0.0)
	var ratio := _patience_remaining / patience_seconds if patience_seconds > 0.0 else 0.0
	GlobalSignals.patience_updated.emit(ratio)

	if _patience_remaining <= 0.0:
		_on_patience_expired()


func place_order(_legacy_arg: String = "") -> void:
	var ingredient_count := 3 if time_period == NPCResource.TimePeriod.FUTURE else 2
	var recipe := CoffeeRecipe.gen_random_recipe(ingredient_count)
	ordered_drink = OrderManager.place_order(recipe)
	_has_ordered = true
	_start_patience()

	print("LOGGING customer_npc: place_order order_drink: ", ordered_drink)


func get_ordered_drink() -> String:
	return ordered_drink


func on_leave() -> void:
	_patience_running = false
	_is_resolving = true
	OrderManager.clear_order()
	GlobalSignals.patience_updated.emit(0.0)


func try_serve_cup(cup: CoffeeCup) -> bool:
	if cup == null:
		return false

	print("LOGGING customer_npc.gd: cup ", [cup.brew_base, cup.brew_temp, cup.brew_topping, cup.brew_ingredients])
	print(_queue_active, " ", _has_ordered, " ", _is_resolving, " ", _is_in_dialogue)
	if not _queue_active or not _has_ordered or _is_resolving or _is_in_dialogue:
		return false

	var recipe := cup.get_recipe()
	if recipe == null or not recipe.is_valid():
		return false

	## debug only delete later
	OrderManager.set_from_cup(
		cup.brew_temp,
		cup.brew_base,
		cup.brew_topping,
		cup.brew_ingredients
	)

	_patience_running = false
	_is_resolving = true

	var success := OrderManager.resolve_order(recipe)
	OrderManager.clear_current()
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
	if not _queue_active or _is_resolving or _is_in_dialogue or _has_ordered:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			_start_dialogue(START_CUE)
			get_viewport().set_input_as_handled()


func _start_dialogue(cue: String) -> void:
	if dialogue_resource == null:
		push_warning("CustomerNPC has no dialogue_resource")
		return
	DialogueManager.show_dialogue_balloon(dialogue_resource, cue, [self])


func _on_dialogue_started(_resource: DialogueResource) -> void:
	_is_in_dialogue = true


func _on_dialogue_ended(resource: DialogueResource) -> void:
	_is_in_dialogue = false
	if resource != dialogue_resource or not _is_resolving:
		return

	left_counter.emit()
	queue_free()


func _find_camera_movement() -> CameraMovement:
	return get_tree().get_first_node_in_group("camera_movement") as CameraMovement
