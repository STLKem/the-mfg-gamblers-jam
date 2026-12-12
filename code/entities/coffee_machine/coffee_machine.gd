class_name CoffeeMachine
extends StaticBody3D

############################################################################
## CONSTS/GLOBALS
############################################################################


const TEMP_NAMES: Array[String] = CoffeeRecipe.TEMP
const BASES: Array[String] = CoffeeRecipe.BASE
## How close the cup must be to CupSlot to snap in.
const CUP_SLOT_SNAP_DISTANCE: float = 0.3
const INGREDIENT_DROP_MARGIN: float = 0.25

@onready var temp_gauge: Node = $Main_body/Temperature_gauge
@onready var screen: MeshInstance3D = $Main_body/Screen

@onready var _body_collision: CollisionShape3D = $BodyCollision
@onready var _cup_collision: CollisionShape3D = $CupCollision
@onready var _cup_slot_marker: Marker3D = $CupSlotAnchor
@onready var _ingredients_display: Marker3D = $IngredientsDisplay

var temp_index: int = 0
var base_index: int = 0
var _slotted_cup: CoffeeCup = null
var _loaded_ingredients: Array[String] = []

############################################################################
## FUNCS
############################################################################

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		AudioManager.stop(AudioManager._current_music)

func _ready() -> void:
	add_to_group("coffee_machine")
	# Layer 2 = drag obstacle only. Stay off layer 1 so mouse can still pick the cup in the slot.
	collision_layer = 2
	collision_mask = 0
	if temp_gauge != null and temp_gauge.has_method("set_temp"):
		temp_gauge.max_temp = 2
		temp_gauge.set_temp(0)
	# Defer so button components have joined the group.
	call_deferred("_connect_buttons")
	
	if screen != null and screen.has_method("_change_screen"):
		screen._change_screen(base_index)


func _connect_buttons() -> void:
	for item in get_tree().get_nodes_in_group(GlobalConstants.COFFEE_BUTTONS_GROUP):
		if not (item is Node) or not is_ancestor_of(item):
			continue
		if item.has_signal("button_pressed") and not item.button_pressed.is_connected(_on_button_pressed):
			item.button_pressed.connect(_on_button_pressed)
	


func _on_button_pressed(button_number: int) -> void:
	match button_number:
		0:
			_time_travel()
		1:
			_cycle_temp()
		2:
			_prev_coffee()
		3:
			_next_coffee()
		4:
			_make_coffee()


func get_slot_transform() -> Transform3D:
	return _cup_slot_marker.global_transform

func _time_travel() -> void:
	GlobalSignals.timeloop_initiated.emit()

func try_snap_cup(cup: CoffeeCup) -> bool:
	if cup == null:
		return false
	if _slotted_cup != null and is_instance_valid(_slotted_cup) and _slotted_cup != cup:
		return false
	_slotted_cup = cup
	# Exact CupSlot pose — do not raycast onto the table.
	cup.place_upright_at(_cup_slot_marker.global_position)
	return true


func release_cup(cup: CoffeeCup) -> void:
	if _slotted_cup == cup:
		_slotted_cup = null


func has_cup() -> bool:
	return _slotted_cup != null and is_instance_valid(_slotted_cup)


func get_cup() -> CoffeeCup:
	if has_cup():
		return _slotted_cup
	return null

func try_add_ingredients(ing_id: String) -> void:
	#if the thing exists, just ignore it
	if ing_id not in _loaded_ingredients:
		_loaded_ingredients.append(ing_id)

func _clear_ingredients() -> void:
	_loaded_ingredients.clear()
	_refresh_ingredient_display()
	
func _refresh_ingredient_display() -> void:
	const CUBE_SIZE := 0.04
	const SPACING := 0.6

	for child in _ingredients_display.get_children():
		child.queue_free()
	
	var start_z := -SPACING * (_loaded_ingredients.size() - 1) * 0.5

	#make ze cube
	for i in _loaded_ingredients.size():
		var cube: MeshInstance3D= MeshInstance3D.new()
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = Vector3.ONE * CUBE_SIZE
		cube.mesh = mesh

		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = CoffeeRecipe.color_of(_loaded_ingredients[i])
		cube.material_override = mat

		#the models need to not fucking clip into the thing, the 0.5 on cube_size is cuz the coffee machien is scaled 2x
		cube.position = Vector3(0.0, CUBE_SIZE * 0.5, start_z + SPACING * i)
		_ingredients_display.add_child(cube)




func is_near_slot(world_pos: Vector3, max_distance: float = CUP_SLOT_SNAP_DISTANCE) -> bool:
	# XZ only — cup sits on the table, slot Y differs, 3D distance falsely fails snap.
	var slot := _cup_slot_marker.global_position
	var dx := world_pos.x - slot.x
	var dz := world_pos.z - slot.z
	return dx * dx + dz * dz <= max_distance * max_distance


func is_cup_near_slot(cup: CoffeeCup, max_distance: float = CUP_SLOT_SNAP_DISTANCE) -> bool:
	if cup == null:
		return false
	return is_near_slot(cup.global_position, max_distance)

## Func to ensure cup does not go through CupCollision
func blocks_cup(world_pos: Vector3, rad: float) -> bool:
	return _circle_overlaps_box_xz(_cup_collision, world_pos, rad)

## Checks if cup is within BodyCollision, if so, adjusts position to not clip into coffee_machine
func is_in_coffee_machine(world_pos: Vector3) -> bool:
	return _circle_overlaps_box_xz(_body_collision, world_pos, 0.0)

## sets y pos
func get_body_lift_y() -> float:
	return _cup_slot_marker.global_transform.origin.y

## Helper func to determine if within xz coords, ignoring y cuz we set it here
func _circle_overlaps_box_xz(shape_node: CollisionShape3D, world_pos: Vector3, rad: float) -> bool:
	var box := shape_node.shape as BoxShape3D
	if box == null:
		return false
	
	var local_coord := shape_node.to_local(world_pos)
	var half := box.size * .5
	# The machine is scaled 2x in the world, so convert the radius to local units.
	var local_radius := rad / shape_node.global_basis.get_scale().x
	var dx := maxf(absf(local_coord.x) - half.x, 0.0)
	var dz := maxf(absf(local_coord.z) - half.z, 0.0)
	return dx * dx + dz * dz <= local_radius * local_radius


func _cycle_temp() -> void:
	if temp_gauge != null and temp_gauge.has_method("raise_temp"):
		temp_index = int(temp_gauge.raise_temp())
	else:
		temp_index = (temp_index + 1) % TEMP_NAMES.size()


func _prev_coffee() -> void:
	base_index = (base_index - 1 + BASES.size()) % BASES.size()
	_set_coffee_screen(base_index)
	AudioManager.play(AudioManager.Sounds.coffee_select_medium)
	
func _next_coffee() -> void:
	base_index = (base_index + 1) % BASES.size()
	_set_coffee_screen(base_index)
	AudioManager.play(AudioManager.Sounds.coffee_select_medium)
	
func _set_coffee_screen(base_number: int):
	screen._change_screen(base_number)

func _make_coffee() -> void:
	
	if not has_cup():
		return

	AudioManager.play_in_pos(AudioManager.Sounds.coffee_machine, $CupSlotAnchor)
	
	var cup : CoffeeCup= _slotted_cup
	var temp_name : String= TEMP_NAMES[clampi(temp_index, 0, TEMP_NAMES.size() - 1)]
	var base_name : String= BASES[clampi(base_index, 0, BASES.size() - 1)]
	# Re-brew replaces whatever was in the cup (including topping).
	#TODO: add 3rd argument(milk/ingredients Array[String])
	cup.apply_brew(temp_name, base_name)
	_clear_ingredients()
