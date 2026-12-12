class_name NPCManager
extends Node3D

@export var npc_resources: Array[NPCResource] = []
@export var npc_scene: PackedScene = preload("res://code/entities/customer_npc/customer_npc.tscn")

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
	var front := get_front_npc()
	if front == null:
		return
	# try_serve_cup only succeeds when an order exists / cup has coffee.
	front.try_serve_cup(body as CoffeeCup)


## Spawns up to 4 NPCs from npc_resources onto NpcMarker1..4 in shuffled order.
func spawn_all_npcs() -> void:
	clear_npcs()
	
	var picks: Array[NPCResource] = npc_resources.duplicate(true)
	picks.shuffle()
	
	if picks.is_empty():
		push_warning("NPCManager.spawn_all_npcs: no npc_resources assigned")
		return
		
	if npc_scene == null:
		push_warning("NPCManager: npc_scene is null")
		
	for i in GlobalConstants.MAX_NPC_AT_QUEUE:
		var npc: CustomerNPC = npc_scene.instantiate()
		add_child(npc)
		npc.apply_npc_resource(picks[i])
		_place_at_marker(npc, i)
		npc.set_queue_active(false)
		npc.left_counter.connect(_on_npc_left.bind(npc))
		_queue.append(npc)

	_activate_front()


func clear_npcs() -> void:
	for npc in _queue:
		if is_instance_valid(npc) and not npc.is_queued_for_deletion():
			npc.queue_free()
	_queue.clear()
	OrderManager.clear_order()
	GlobalSignals.patience_updated.emit(0.0)


func _on_npc_left(npc: CustomerNPC) -> void:
	var idx: int = _queue.find(npc)
	if idx >= 0:
		_queue.remove_at(idx)
	
	print("LOGGING npc_manager.gd: _queue.size(): ", _queue.size())
	if _queue.size() <= 0:
		print("inside wtf")
		GlobalSignals.all_npcs_served.emit()
	
	call_deferred("_advance_queue")


func _advance_queue() -> void:
	for i in _queue.size():
		_place_at_marker(_queue[i], i)
		_queue[i].set_queue_active(false)
	_activate_front()


func _activate_front() -> void:
	if _queue.is_empty():
		return
	_queue[0].set_queue_active(true)


##TODO: make smoother transition instead of snap
func _place_at_marker(npc: CustomerNPC, marker_index: int) -> void:
	if marker_index < 0 or marker_index >= _markers.size():
		return
	var marker: Marker3D = _markers[marker_index]
	if marker == null:
		return
	npc.global_transform = marker.global_transform
