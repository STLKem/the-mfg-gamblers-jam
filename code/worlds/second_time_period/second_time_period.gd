extends Node3D

# Cafe barista loop: machine brew, toppings, FRONT serve spot, NPC orders.

const CUP_SCENE := preload("res://code/entities/items/pickable_items/coffee_test.tscn")

@onready var _camera_movement: CameraMovement = $CameraMovement
@onready var _front_marker: Marker3D = $CameraAngles/FrontMarker
@onready var _machine_marker: Marker3D = $CameraAngles/MachineMarker
@onready var _serve_spot: Marker3D = $ServeSpot
@onready var _cup_park: Marker3D = $CupPark
@onready var _coffee_machine: CoffeeMachine = $CoffeeMachine
@onready var _npc_manager: NPCManager = $NpcManager
#@onready var _bin: Area3D = $TrashBin

var _cup: CoffeeCup = null
var _machine_park_pose: Transform3D
var _park_pose_valid: bool = false


func _ready() -> void:
	GlobalSignals.update_markdown_book.emit(GlobalConstants.TimePeriod.FUTURE)
	_camera_movement.front_marker = _front_marker
	_camera_movement.machine_marker = _machine_marker
	_camera_movement.snap_to_angle(CameraMovement.Angle.FRONT)

	_camera_movement.angle_changed.connect(_on_camera_angle_changed)
	_camera_movement.item_dropped.connect(_on_item_dropped)
	GlobalSignals.cup_consumed.connect(_on_cup_consumed)
	
	AudioManager.background.stream = preload("uid://bkaudrvd5in7h")
	AudioManager.play(AudioManager.Sounds.background)
	
	_spawn_cup()
	_npc_manager.spawn_all_npcs()


func _on_cup_consumed() -> void:
	_cup = null
	call_deferred("_spawn_cup")


func _spawn_cup() -> void:
	if _cup != null and is_instance_valid(_cup):
		return
	_cup = CUP_SCENE.instantiate() as CoffeeCup
	add_child(_cup)
	_cup.place_upright_at(_cup_park.global_position)
	_machine_park_pose = _cup.global_transform
	_park_pose_valid = true
	if _camera_movement.get_current_angle() == CameraMovement.Angle.FRONT:
		_coffee_machine.release_cup(_cup)
		_place_cup_at(_serve_spot.global_transform, false)
	else:
		if _should_snap_to_slot(_cup_park.global_position) and _coffee_machine.try_snap_cup(_cup, false):
			_machine_park_pose = _cup.global_transform
		else:
			_coffee_machine.release_cup(_cup)
			_place_cup_at(_cup_park.global_transform, false)


func _is_machine_pose_valid(world_pos: Vector3) -> bool:
	return world_pos.distance_to(_cup_park.global_position) < world_pos.distance_to(_serve_spot.global_position)


func _on_camera_angle_changed(angle: CameraMovement.Angle) -> void:
	if _cup == null or not is_instance_valid(_cup):
		return

	if _camera_movement.get_picked_item() == _cup:
		_camera_movement.clear_pick()

	if angle == CameraMovement.Angle.FRONT:
		if _is_machine_pose_valid(_cup.global_position):
			_machine_park_pose = _cup.global_transform
			_park_pose_valid = true
		_coffee_machine.release_cup(_cup)
		_place_cup_at(_serve_spot.global_transform, false)
	else:
		var target := _cup_park.global_transform
		if _park_pose_valid and _is_machine_pose_valid(_machine_park_pose.origin):
			target = _machine_park_pose
		# No slide here: the cup is coming back from the front counter.
		if _should_snap_to_slot(target.origin) and _coffee_machine.try_snap_cup(_cup, false):
			_machine_park_pose = _cup.global_transform
			_park_pose_valid = true
		else:
			_coffee_machine.release_cup(_cup)
			_place_cup_at(target, false)


func _on_item_dropped(item: PickableItem) -> void:
	if item == null or not is_instance_valid(item):
		return
	if item is DragableTopping:
		_resolve_dragable_topping_drop(item as DragableTopping)
	elif item is IngredientItem:
		_resolve_ingredient_item_drop(item as IngredientItem)
	elif item is ShelfTopping:
		_resolve_shelf_topping_drop(item as ShelfTopping)
	elif item is CoffeeCup:
		_resolve_cup_drop(item as CoffeeCup)


func _resolve_dragable_topping_drop(topping: DragableTopping) -> void:
	var cup := _find_nearest_filled_cup(topping.global_position)
	if cup != null:
		topping.try_apply_to_cup(cup)
	topping.discard()


func _resolve_ingredient_item_drop(ingredient: IngredientItem) -> void:
	if _coffee_machine.is_ingredient_drop(ingredient.global_position):
		_coffee_machine.try_add_ingredient(ingredient.ingredient_id)


func _resolve_shelf_topping_drop(topping: ShelfTopping) -> void:
	if topping.is_ingredient:
		if _coffee_machine.is_ingredient_drop(topping.global_position):
			_coffee_machine.try_add_ingredient(String(topping.id))
	else:
		var cup := _find_nearest_filled_cup(topping.global_position)
		if cup != null:
			topping.try_apply_to_cup(cup)
	topping.snap_home()
	topping.call_deferred("snap_home")


func _resolve_cup_drop(cup: CoffeeCup) -> void:
	# FRONT serve happens on zone touch during drag; release leaves the cup where it was dropped.
	if _camera_movement.get_current_angle() == CameraMovement.Angle.FRONT:
		cup.place_upright_at(cup.global_position)
		cup.snap_to_surface(cup.global_position)
		return

	#if _bin.overlaps_body(_cup):
	#	_discard_cup(cup)
	#	return

	if _should_snap_to_slot(cup.global_position) and _coffee_machine.try_snap_cup(cup):
		_machine_park_pose = Transform3D(Basis.IDENTITY, _coffee_machine.get_slot_position())
		_park_pose_valid = true
		return

	_coffee_machine.release_cup(cup)
	cup.place_upright_at(cup.global_position)
	cup.snap_to_surface(cup.global_position)
	_machine_park_pose = cup.global_transform
	_park_pose_valid = true

func _discard_cup(cup: CoffeeCup) -> void:
	cup.empty()
	_coffee_machine.release_cup(cup)
	cup.place_upright_at(_cup_park.global_position)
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
	# how close a topping has to be dropped to a cup to land on it (XZ so lifted toppings over the slot still hit)
	const APPLY_RADIUS := 0.4
	var best: CoffeeCup = null
	var best_d := APPLY_RADIUS
	var around_xz := Vector2(around.x, around.z)
	for node in get_tree().get_nodes_in_group("pickable_cups"):
		if node is CoffeeCup:
			var cup := node as CoffeeCup
			if not cup.has_coffee():
				continue
			var d := around_xz.distance_to(Vector2(cup.global_position.x, cup.global_position.z))
			if d <= best_d:
				best_d = d
				best = cup
	if best != null:
		return best
	if _cup != null and is_instance_valid(_cup) and _cup.has_coffee():
		if around_xz.distance_to(Vector2(_cup.global_position.x, _cup.global_position.z)) <= APPLY_RADIUS:
			return _cup
	return null

func _should_snap_to_slot(world_pos: Vector3) -> bool:
	return _coffee_machine.is_in_coffee_machine(world_pos) or _coffee_machine.is_near_slot(world_pos)
