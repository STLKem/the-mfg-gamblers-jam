class_name NPCManager
extends Node3D

const QUEUE_MOVE_DURATION: float = 0.4

## Spoken forms for recipe ids that don't read naturally. Anything else uses its id.
const SPOKEN_NAMES: Dictionary[String, String] = {
	"room": "room temperature",
	"philippe_hot_water": "Philippe hot water",
	"sulfuric_acid": "sulfuric acid",
	"motor_oil": "motor oil",
	"uranium_powder": "uranium powder",
	"anti_matter": "anti-matter",
	"classified_meat": "classified meat",
	"pure_caffeine": "pure caffeine",
	"literal_fire": "literal fire",
	"human_eyes": "human eyes",
	"space_time_fabric": "space-time fabric",
}

@export var npc_resources: Array[NPCResource] = []
## Assigned in the scene — do not preload here (circular load with CustomerNPC).
@export var npc_scene: PackedScene

@onready var _marker_1: Marker3D = $NpcMarker1
@onready var _marker_2: Marker3D = $NpcMarker2
@onready var _marker_3: Marker3D = $NpcMarker3
@onready var _marker_4: Marker3D = $NpcMarker4
@onready var _cup_serve_zone: Area3D = $CupServeZone

var _queue: Array[CustomerNPC] = []
var _markers: Array[Marker3D] = []


func _ready() -> void:
	#GlobalConstants.current_npc_count = QUEUE_SIZE
	_markers = [_marker_1, _marker_2, _marker_3, _marker_4]
	assert(_marker_1 != null, "MARKER MUST NOT BE NULL")
	assert(_marker_2 != null, "MARKER MUST NOT BE NULL")
	assert(_marker_3 != null, "MARKER MUST NOT BE NULL")
	assert(_marker_4 != null, "MARKER MUST NOT BE NULL")
	_cup_serve_zone.body_entered.connect(_on_cup_serve_zone_body_entered)


## Used for making sure only first npc gets the coffee order.
func get_front_npc() -> CustomerNPC:
	if _queue.is_empty():
		return null
	return _queue[0]


func _on_cup_serve_zone_body_entered(body: Node3D) -> void:
	if not (body is CoffeeCup):
		return
	var cup := body as CoffeeCup
	var front := get_front_npc()
	if front != null:
		# try_serve_cup only succeeds when an order exists / cup has coffee.
		front.try_serve_cup(cup)
	var camera := get_tree().get_first_node_in_group("camera_movement") as CameraMovement
	if camera != null:
		camera.release_picked_item(cup)


## Spawns up to 4 NPCs from npc_resources onto NpcMarker1..4 in shuffled order.
func spawn_all_npcs() -> void:
	clear_npcs()
	
	var picks: Array[NPCResource] = npc_resources.duplicate(true)
	picks.shuffle()
	
	if picks.is_empty():
		push_warning("NPCManager.spawn_all_npcs: no npc_resources assigned")
		return
		
	if npc_scene == null:
		npc_scene = load("res://code/entities/customer_npc/customer_npc.tscn") as PackedScene
	if npc_scene == null:
		push_warning("NPCManager: npc_scene is null")
		return

	for i in GlobalConstants.MAX_NPC_AT_QUEUE:
		var npc: CustomerNPC = npc_scene.instantiate()
		add_child(npc)
		npc.apply_npc_resource(picks[i])
		_place_at_marker(npc, i)
		npc.set_queue_active(false)
		npc.left_counter.connect(_on_npc_left.bind(npc))
		npc.order_speech_requested.connect(_on_order_speech_requested.bind(npc))
		_queue.append(npc)

	_activate_front()


func clear_npcs() -> void:
	for npc in _queue:
		if is_instance_valid(npc) and not npc.is_queued_for_deletion():
			npc.queue_free()
	_queue.clear()
	OrderManager.clear_order()
	GlobalSignals.patience_updated.emit(0.0, 0, 0)


func _on_npc_left(npc: CustomerNPC) -> void:
	var idx: int = _queue.find(npc)
	if idx >= 0:
		_queue.remove_at(idx)
	
	print("LOGGING npc_manager.gd: _queue.size(): ", _queue.size())
	if _queue.size() <= 0:
		print("inside wtf")
		GlobalSignals.all_npcs_served.emit()
	else:
		GlobalSignals.npc_left_counter.emit()
	
	call_deferred("_advance_queue")


func _advance_queue() -> void:
	for i in _queue.size():
		_animate_to_marker(_queue[i], i)
		_queue[i].set_queue_active(false)
	_activate_front()


func _activate_front() -> void:
	if _queue.is_empty():
		return
	_queue[0].set_queue_active(true)


## Signal args come first; .bind(npc) is appended after.
func _on_order_speech_requested(recipe: CoffeeRecipe, npc: CustomerNPC) -> void:
	var speech := _generate_order_speech(recipe, npc.cute_npc_resouce)
	npc.set_ordered_drink_speech(speech)


## Human-sounding order line for dialogue, flavoured by the NPC's speech style.
func _generate_order_speech(recipe: CoffeeRecipe, npc_resource: NPCResource = null) -> String:
	if recipe == null:
		return ""
	var style := NPCResource.OrderSpeechStyle.NATURAL
	if npc_resource != null:
		style = npc_resource.order_speech_style
	match style:
		NPCResource.OrderSpeechStyle.DRAMATIC:
			return _speech_dramatic(recipe)
		NPCResource.OrderSpeechStyle.PRECISE:
			return _speech_precise(recipe)
		NPCResource.OrderSpeechStyle.HESITANT:
			return _speech_hesitant(recipe)
		NPCResource.OrderSpeechStyle.FLIRTY:
			return _speech_flirty(recipe)
		_:
			return _speech_natural(recipe)


func _speech_natural(recipe: CoffeeRecipe) -> String:
	if recipe.get_temp().is_empty() or recipe.get_base().is_empty():
		return ""
	var line := "a %s %s" % [_spoken_name(recipe.get_temp()), _spoken_name(recipe.get_base())]
	var ings := _spoken_list(recipe.get_ingredients())
	if not ings.is_empty():
		line += " with " + _join_natural(ings)
	var topping := recipe.get_topping()
	if not topping.is_empty():
		line += ", topped with " + _spoken_name(topping)
	return line


func _speech_dramatic(recipe: CoffeeRecipe) -> String:
	var bits: PackedStringArray = [
		"a %s %s" % [_spoken_name(recipe.get_temp()), _spoken_name(recipe.get_base())]
	]
	var ings := _spoken_list(recipe.get_ingredients())
	if not ings.is_empty():
		bits.append("like, absolutely loaded with " + _join_natural(ings))
	var topping := recipe.get_topping()
	if not topping.is_empty():
		bits.append("and don't you dare forget the " + _spoken_name(topping))
	return " — ".join(bits)


func _speech_precise(recipe: CoffeeRecipe) -> String:
	var parts: PackedStringArray = [
		"One %s %s" % [_spoken_name(recipe.get_temp()), _spoken_name(recipe.get_base())]
	]
	var ings := _spoken_list(recipe.get_ingredients())
	if not ings.is_empty():
		parts.append(_join_natural(ings).capitalize())
	var topping := recipe.get_topping()
	if not topping.is_empty():
		parts.append("%s on top" % _spoken_name(topping).capitalize())
	return ". ".join(parts)


func _speech_hesitant(recipe: CoffeeRecipe) -> String:
	var line := "a... %s %s" % [_spoken_name(recipe.get_temp()), _spoken_name(recipe.get_base())]
	var ings := _spoken_list(recipe.get_ingredients())
	if not ings.is_empty():
		line += "... with " + _join_natural(ings)
	var topping := recipe.get_topping()
	if not topping.is_empty():
		line += ", and, um, %s on top" % _spoken_name(topping)
	return line


func _speech_flirty(recipe: CoffeeRecipe) -> String:
	var line := "a %s %s" % [_spoken_name(recipe.get_temp()), _spoken_name(recipe.get_base())]
	var ings := _spoken_list(recipe.get_ingredients())
	if not ings.is_empty():
		line += " with " + _join_natural(ings)
	var topping := recipe.get_topping()
	if not topping.is_empty():
		line += "... and a little %s on top for me" % _spoken_name(topping)
	return line


func _spoken_name(id: String) -> String:
	return SPOKEN_NAMES.get(id, id.replace("_", " "))


func _join_natural(items: Array[String]) -> String:
	if items.is_empty():
		return ""
	if items.size() == 1:
		return items[0]
	if items.size() == 2:
		return "%s and %s" % [items[0], items[1]]
	var head_parts: PackedStringArray = []
	for i in range(items.size() - 1):
		head_parts.append(items[i])
	return "%s, and %s" % [", ".join(head_parts), items[items.size() - 1]]


func _spoken_list(ids: Array[String]) -> Array[String]:
	var words: Array[String] = []
	for id in ids:
		if not id.is_empty():
			words.append(_spoken_name(id))
	return words


func _place_at_marker(npc: CustomerNPC, marker_index: int) -> void:
	if marker_index < 0 or marker_index >= _markers.size():
		return
	var marker: Marker3D = _markers[marker_index]
	if marker == null:
		return
	npc.global_transform = marker.global_transform


func _animate_to_marker(npc: CustomerNPC, marker_index: int) -> void:
	if marker_index < 0 or marker_index >= _markers.size():
		return
	var marker: Marker3D = _markers[marker_index]
	if marker == null:
		return

	var tween := npc.create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(npc, "global_position", marker.global_position, QUEUE_MOVE_DURATION)
	tween.parallel().tween_property(npc, "global_rotation", marker.global_rotation, QUEUE_MOVE_DURATION)


func _on_cup_serve_zone_area_entered(_area: Area3D) -> void:
	pass # Replace with function body.
