extends Node3D

# Cafe barista loop: machine brew, toppings, FRONT serve spot, NPC orders.

const CUSTOMER_NPC_SCENE := preload("res://code/entities/customer_npc/customer_npc.tscn")
const CUP_SCENE := preload("res://code/entities/items/pickable_items/coffee_test.tscn")

@onready var _camera_movement: CameraMovement = $CameraMovement
@onready var _front_marker: Marker3D = $CameraAngles/FrontMarker
@onready var _machine_marker: Marker3D = $CameraAngles/MachineMarker
@onready var _npc_spawn: Marker3D = $NpcSpawnPoint
@onready var _serve_spot: Marker3D = $ServeSpot
@onready var _cup_park: Marker3D = $CupPark
#@onready var _cup_slot_anchor: Marker3D = $CupSlotAnchor
@onready var _coffee_machine: CoffeeMachine = $CoffeeMachine

var _cup: CoffeeCup = null
var _machine_park_pose: Transform3D
var _park_pose_valid: bool = false
var _npc_served: int = 0

func _ready() -> void:
	_camera_movement.front_marker = _front_marker
	_camera_movement.machine_marker = _machine_marker
	#_coffee_machine.cup_slot_anchor = _cup_slot_anchor
	_camera_movement.snap_to_angle(CameraMovement.Angle.FRONT)

	_camera_movement.angle_changed.connect(_on_camera_angle_changed)
	_camera_movement.item_dropped.connect(_on_item_dropped)
	GlobalSignals.request_next_npc.connect(_on_request_next_npc)
	GlobalSignals.cup_consumed.connect(_on_cup_consumed)
	#GlobalSignals.timeloop_initiated.connect(_on_timeloop_initiated)

	_spawn_cup()
	_spawn_npc()


func _on_request_next_npc() -> void:
	if _npc_served >= GlobalConstants.MAX_NPCS_IN_WORLD:
		return
	
	print("LOGGING shynor_test.gd: _on_request_next_npc called")
	call_deferred("_spawn_npc")

func _on_cup_consumed() -> void:
	_cup = null
	call_deferred("_spawn_cup")


func _spawn_npc() -> void:
	if _find_active_npc() != null:
		return
	 
	_npc_served += 1
	var npc := CUSTOMER_NPC_SCENE.instantiate() as CustomerNPC
	add_child(npc)
	npc.global_transform = _npc_spawn.global_transform
	npc.place_order()
	print("LOGGING shynor_test.gd: _spawn_npc npc added")

#func _on_timeloop_initiated() -> void:
	#_npc_served = 0
	#var npc: TrialNpc = _find_active_npc()
	#if npc != null:
		#npc.queue_free()
	#
	#_spawn_npc() ## TODO: change to have a better logic, possibly reporting to some node that timeloop was initiated
	#print("LOGGING shynor_test.gd: _on_timeloop_initiated timelooping back")

func _spawn_cup() -> void:
	if _cup != null and is_instance_valid(_cup):
		return
	_cup = CUP_SCENE.instantiate() as CoffeeCup
	add_child(_cup)
	_cup.place_upright_at(_cup_park.global_position)
	_cup.snap_to_surface(_cup_park.global_position)
	_machine_park_pose = _cup.global_transform
	_park_pose_valid = true


func _on_camera_angle_changed(angle: CameraMovement.Angle) -> void:
	if _cup == null or not is_instance_valid(_cup):
		return
	
	_camera_movement.force_drop()
	if angle == CameraMovement.Angle.FRONT:
		_machine_park_pose = _cup.global_transform
		_park_pose_valid = true
		_coffee_machine.release_cup(_cup)
		_place_cup_at(_serve_spot.global_transform, true)
	else:
		var target := _machine_park_pose if _park_pose_valid else _cup_park.global_transform
		# Restore CupSlot exactly when park was at the machine; never raycast onto the table.
		if _coffee_machine.is_near_slot(target.origin) and _coffee_machine.try_snap_cup(_cup):
			_machine_park_pose = _cup.global_transform
			_park_pose_valid = true
		else:
			_coffee_machine.release_cup(_cup)
			_place_cup_at(target, false)


func _on_item_dropped(item: PickableItem) -> void:
	if item == null or not is_instance_valid(item):
		return
	if item is ShelfTopping:
		_resolve_topping_drop(item as ShelfTopping)
	elif item is CoffeeCup:
		_resolve_cup_drop(item as CoffeeCup)


func _resolve_topping_drop(topping: ShelfTopping) -> void:
	var drop_pos := topping.global_position
	var cup := _find_nearest_filled_cup(drop_pos)
	if cup != null:
		topping.try_apply_to_cup(cup)
	# Physical shelf piece always returns home — never stays piled on the cup.
	topping.snap_home()
	topping.call_deferred("snap_home")
	var shelf := get_node_or_null("ToppingShelf") as ToppingShelf
	if shelf != null:
		shelf.force_all_home()


func _resolve_cup_drop(cup: CoffeeCup) -> void:
	if _camera_movement.get_current_angle() == CameraMovement.Angle.FRONT:
		var npc := _find_active_npc()
		if npc != null and npc.is_drop_near(cup) and npc.try_serve_cup(cup):
			_cup = null
			return
		_place_cup_at(_serve_spot.global_transform, true)
		return

	if _coffee_machine.is_in_coffee_machine(cup.global_position) and _coffee_machine.try_snap_cup(cup):
		_machine_park_pose = cup.global_transform
		_park_pose_valid = true
		return

	_coffee_machine.release_cup(cup)
	cup.place_upright_at(cup.global_position)
	cup.snap_to_surface(cup.global_position)
	_machine_park_pose = cup.global_transform
	_park_pose_valid = true


func _place_cup_at(xform: Transform3D, stick_to_surface: bool = true) -> void:
	if _cup == null or not is_instance_valid(_cup):
		return
	_cup.place_upright_at(xform.origin)
	if stick_to_surface:
		_cup.snap_to_surface(xform.origin)


func _find_nearest_filled_cup(around: Vector3) -> CoffeeCup:
	var best: CoffeeCup = null
	var best_d := 0.85
	for node in get_tree().get_nodes_in_group("pickable_cups"):
		if node is CoffeeCup:
			var cup := node as CoffeeCup
			if not cup.has_coffee():
				continue
			var d := around.distance_to(cup.global_position)
			if d <= best_d:
				best_d = d
				best = cup
	if best != null:
		return best
	if _cup != null and is_instance_valid(_cup) and _cup.has_coffee():
		if around.distance_to(_cup.global_position) <= 0.85:
			return _cup
	return null


func _find_active_npc() -> CustomerNPC:
	for node in get_tree().get_nodes_in_group("customer_npc"):
		if node is CustomerNPC and is_instance_valid(node) and not node.is_queued_for_deletion():
			return node as CustomerNPC
	return null
