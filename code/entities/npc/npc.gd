extends StaticBody3D

class_name NPC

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
	assert(dialogue_resource != null, "NPC required dialogue resource to work!!!!!!")
	_click_body.input_event.connect(_on_click_body_input_event)

func _process(delta: float) -> void:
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
	
	print("LOGGING trial_npc: place_order order_drink: ", ordered_drink)
	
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
	print("LOGGING trial_npc.gd: cup ", [cup.brew_base, cup.brew_temp, cup.brew_topping])
	
	var recipe := cup.get_recipe()
	if recipe.is_empty():
		return false
	
	CoffeeManager.set_from_cup(cup.brew_temp, cup.brew_base, cup.brew_topping)
	
	var success: bool = is_order_correct()
	GlobalSignals.order_resolved.emit(success)
	CoffeeManager.clear_coffee_current()
	GlobalSignals.cup_consumed.emit()
	cup.queue_free()

	if success:
		_start_dialogue(GlobalConstants.SERVE_CORRECT_CUE)
	else:
		_start_dialogue(GlobalConstants.SERVE_WRONG_CUE)
	return true

# des:
# why do we have it? who made this function, can i remove it?
func receive_dropped_coffee(_recipe: String) -> void:
	pass

func is_drop_near(cup: CoffeeCup, max_distance: float = 1.0) -> bool:
	print("LOGGGING npc.gd: is_drop_near called")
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

	_start_dialogue(GlobalConstants.TOO_SLOW_CUE)


func _on_click_body_input_event(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if _is_resolving or _is_in_dialogue or _has_ordered:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			_start_dialogue(GlobalConstants.START_CUE)
			get_viewport().set_input_as_handled()


func _start_dialogue(cue: String) -> void:
	if dialogue_resource == null:
		push_warning("TrialNpc has no dialogue_resource")
		return
	DialogueManager.show_dialogue_balloon(dialogue_resource, cue, [self])
