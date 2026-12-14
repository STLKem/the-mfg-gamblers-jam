class_name CoffeeMachine
extends StaticBody3D

############################################################################
## CONSTS/GLOBALS
############################################################################


const TEMP_NAMES: Array[String] = CoffeeRecipe.TEMP
const BASES: Array[String] = CoffeeRecipe.BASE
## How close the cup must be to CupSlot to snap in.
const CUP_SLOT_SNAP_DISTANCE: float = 0.3
const MAX_INGREDIENTS: int = 4
const TUBE_SHADER: Shader = preload("res://shaders/CoffeeMachine/coffee_machine_tube.gdshader")
const LIQUID_SHADER: Shader = preload("res://shaders/CoffeeMachine/coffee_machine_liquid.gdshader")

## Radius of the liquid in the tube (the tube's inside radius is 0.104)
@export var layer_radius: float = 0.1
## thickness of one ingredient layer, four to fill the tube
@export var layer_height: float = 0.07
## radius of the glass pane in the tube window
@export var glass_radius: float = 0.125
## Seconds for a layer to pour in/ for tube to drain
@export var pour_time: float = 0.45
# length our coffee streams in seconds
@export var brew_stream_time: float = 1.0

@onready var temp_gauge: Node = $Main_body/Temperature_gauge
@onready var screen: MeshInstance3D = $Main_body/Screen

@onready var _body_collision: CollisionShape3D = $BodyCollision
@onready var _cup_collision: CollisionShape3D = $CupCollision
@onready var _cup_slot_marker: Marker3D = $CupSlotAnchor
@onready var _ingredient_slots: Node3D = $IngredientSlots
@onready var _ingredient_drop_shape: CollisionShape3D = $IngredientDropZone/CollisionShape3D

# discard labels
@onready var _ingredient_discard: Label3D = $DiscardIngredients
@onready var _cup_discard: Label3D = $DiscardCup
@onready var _ingredient_arrow: Label3D = $IngredientArrow

#scnozz
@onready var _nozzle: Marker3D = $Nozzle

var temp_index: int = 0
var base_index: int = 0
var _slotted_cup: CoffeeCup = null
var _loaded_ingredients: Array[String] = []
## Tween to have the cup boogie into its anchor
var _snap_tween: Tween
var _liquid_mat: ShaderMaterial
var _fill_tween: Tween
## How many layers' worth of liquid is showing right now
var _fill: float = 0.0
var _arrow_base_z: float = 0.0

############################################################################
## FUNCS
############################################################################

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
	_open_tube_window()
	_build_liquid()
	if _ingredient_arrow != null:
		_arrow_base_z = _ingredient_arrow.position.z
		_ingredient_arrow.visible = false


# for pop up elements showing u can discard
func _process(_delta: float) -> void:
	_ingredient_discard.visible = not _loaded_ingredients.is_empty()
	_cup_discard.visible = _any_cup_has_coffee()
	_update_ingredient_arrow()


func _update_ingredient_arrow() -> void:
	if _ingredient_arrow == null:
		return
	var camera := get_tree().get_first_node_in_group("camera_movement") as CameraMovement
	var holding_ingredient := false
	if camera != null:
		var picked := camera.get_picked_item()
		holding_ingredient = picked is IngredientItem or (picked is ShelfTopping and (picked as ShelfTopping).is_ingredient)
	_ingredient_arrow.visible = holding_ingredient
	if holding_ingredient:
		_ingredient_arrow.position.z = _arrow_base_z + sin(Time.get_ticks_msec() * 0.006) * 0.035

# check if cups exist
func _any_cup_has_coffee() -> bool:
	for cup: CoffeeCup in get_tree().get_nodes_in_group("pickable_cups"):
		if cup.has_coffee() or not cup.get_recipe().get_topping().is_empty():
			return true
	return false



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


func _time_travel() -> void:
	print("LOGGING coffee_machine.gd: _time_travel initiated")
	GlobalSignals.timeloop_initiated.emit()


func try_snap_cup(cup: CoffeeCup, animate: bool = true) -> bool:
	if cup == null:
		return false
	if _slotted_cup != null and is_instance_valid(_slotted_cup) and _slotted_cup != cup:
		return false
	_slotted_cup = cup
	if _snap_tween != null:
		_snap_tween.kill()
	if not animate:
		# Exact CupSlot pose — do not raycast onto the table.
		cup.place_upright_at(_cup_slot_marker.global_position)
		return true
	# Slide from where it was dropped into the exact CupSlot pose.
	cup.place_upright_at(cup.global_position)
	_snap_tween = cup.create_tween()
	_snap_tween.tween_property(cup, "global_position", _cup_slot_marker.global_position, 0.12)
	return true


func release_cup(cup: CoffeeCup) -> void:
	if _slotted_cup == cup:
		_slotted_cup = null
		# A grab mid-slide must not be pulled back to the slot.
		if _snap_tween != null:
			_snap_tween.kill()


func get_slot_position() -> Vector3:
	return _cup_slot_marker.global_position


func has_cup() -> bool:
	return _slotted_cup != null and is_instance_valid(_slotted_cup)


func get_slotted_cup() -> CoffeeCup:
	if has_cup():
		return _slotted_cup
	return null


func get_loaded_ingredient_count() -> int:
	return _loaded_ingredients.size()


func try_add_ingredient(ing_id: String) -> bool:
	if ing_id.is_empty():
		return false
	if ing_id in _loaded_ingredients:
		return false
	if _loaded_ingredients.size() >= MAX_INGREDIENTS:
		return false
	_loaded_ingredients.append(ing_id)
	_refresh_ingredient_display(true)
	AudioManager.play(AudioManager.Sounds.coffee_bag)
	return true


func is_ingredient_drop(world_pos: Vector3) -> bool:
	if _ingredient_drop_shape == null:
		return false
	var box := _ingredient_drop_shape.shape as BoxShape3D
	if box == null:
		return false
	var local := _ingredient_drop_shape.to_local(world_pos)
	var half := box.size * 0.5
	return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z


func _clear_ingredients() -> void:
	_loaded_ingredients.clear()
	_refresh_ingredient_display()


## Sends the loaded ingredients to the liquid shader, oldest at the bottom, like oil on water
func _refresh_ingredient_display(animate_newest: bool = false) -> void:
	if _liquid_mat == null:
		return
	var count := _loaded_ingredients.size()
	var colors := PackedColorArray()
	for i in MAX_INGREDIENTS:
		colors.append(CoffeeRecipe.color_of(_loaded_ingredients[i]) if i < count else Color.BLACK)
	# While draining, keep the old colours until the tube is empty.
	if count > 0:
		_liquid_mat.set_shader_parameter("layer_colors", colors)
		_liquid_mat.set_shader_parameter("layer_count", count)

	if _fill_tween != null:
		_fill_tween.kill()
	_fill_tween = create_tween()
	if animate_newest and count > 0:
		_set_fill(float(count - 1))
		_fill_tween.tween_method(_set_fill, float(count - 1), float(count), pour_time)
		_pour_stream(colors[count - 1], float(count - 1))
	else:
		# brewing: the tube drains
		_fill_tween.tween_method(_set_fill, _fill, float(count), pour_time)
		if count == 0:
			_fill_tween.tween_callback(func() -> void: _liquid_mat.set_shader_parameter("layer_count", 0))


func _set_fill(layers: float) -> void:
	_fill = layers
	_liquid_mat.set_shader_parameter("fill_layers", layers)


#  stream from the top of the tube down to the liquid while a layer pours in
func _pour_stream(color: Color, layers_below: float) -> void:
	var tube_top := layer_height * float(MAX_INGREDIENTS)
	var bottom := layer_height * layers_below
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.012
	mesh.bottom_radius = 0.012
	mesh.height = tube_top - bottom
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.25
	var stream := MeshInstance3D.new()
	stream.mesh = mesh
	stream.material_override = mat
	stream.position = Vector3(0.0, (tube_top + bottom) * 0.5, 0.0)
	_ingredient_slots.add_child(stream)
	get_tree().create_timer(pour_time).timeout.connect(stream.queue_free)



func is_near_slot(world_pos: Vector3, max_distance: float = CUP_SLOT_SNAP_DISTANCE) -> bool:
	# XZ only — cup sits on the table, slot Y differs, 3D distance falsely fails snap.
	var slot := _cup_slot_marker.global_position
	var dx := world_pos.x - slot.x
	var dz := world_pos.z - slot.z
	return dx * dx + dz * dz <= max_distance * max_distance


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
	
	if not has_cup() or _slotted_cup.is_pouring():
		return
	AudioManager.play(AudioManager.Sounds.coffee_machine)
	var cup: CoffeeCup = _slotted_cup
	var temp_name: String = TEMP_NAMES[clampi(temp_index, 0, TEMP_NAMES.size() - 1)]
	var base_name: String = BASES[clampi(base_index, 0, BASES.size() - 1)]
	_brew_stream(_average_ingredient_color())
	cup.apply_brew(temp_name, base_name, _loaded_ingredients.duplicate())
	cup.play_fill(brew_stream_time)
	_clear_ingredients()


## Swaps the body material for one that cuts a window into the tube and puts the glass pane instead
func _open_tube_window() -> void:
	var body_mesh := get_node_or_null("Main_body/3D_CoffeMachine60") as MeshInstance3D
	if body_mesh == null:
		return
	var old_mat := body_mesh.get_active_material(0) as ShaderMaterial
	var mat := ShaderMaterial.new()
	mat.shader = TUBE_SHADER
	if old_mat != null:
		for param in ["Color", "Data", "FloatParameter"]:
			var value: Variant = old_mat.get_shader_parameter(param)
			if value != null:
				mat.set_shader_parameter(param, value)

	var fallback_color := load("res://assets/Texture/TexPaletteMain.png") as Texture2D
	var fallback_data := load("res://assets/Texture/TexData.png") as Texture2D
	if mat.get_shader_parameter("Color") == null and fallback_color != null:
		mat.set_shader_parameter("Color", fallback_color)
	if mat.get_shader_parameter("Data") == null and fallback_data != null:
		mat.set_shader_parameter("Data", fallback_data)
	if mat.get_shader_parameter("FloatParameter") == null:
		mat.set_shader_parameter("FloatParameter", 4.0)
	mat.set_shader_parameter("tube_base", _ingredient_slots.global_position)
	body_mesh.set_surface_override_material(0, mat)

	var tube_height := layer_height * float(MAX_INGREDIENTS)
	var glass_mesh := CylinderMesh.new()
	glass_mesh.top_radius = glass_radius
	glass_mesh.bottom_radius = glass_radius
	glass_mesh.height = tube_height
	glass_mesh.radial_segments = 24
	var glass_mat := StandardMaterial3D.new()
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.albedo_color = Color(0.8, 0.95, 1.0, 0.16)
	glass_mat.roughness = 0.05
	glass_mat.metallic_specular = 1.0
	var glass := MeshInstance3D.new()
	glass.name = "TubeGlass"
	glass.mesh = glass_mesh
	glass.material_override = glass_mat
	glass.position = _ingredient_slots.position + Vector3(0.0, tube_height * 0.5, 0.0)
	add_child(glass)


## one cylinder filling the inside of the tube. the shader decides how much of it shows and in what colours
func _build_liquid() -> void:
	var tube_height := layer_height * float(MAX_INGREDIENTS)
	var mesh := CylinderMesh.new()
	mesh.top_radius = layer_radius
	mesh.bottom_radius = layer_radius
	mesh.height = tube_height
	mesh.radial_segments = 24
	var noise := FastNoiseLite.new()
	noise.frequency = 0.02
	var noise_image: Image = noise.get_seamless_image(128, 128)
	var noise_tex := ImageTexture.create_from_image(noise_image)
	_liquid_mat = ShaderMaterial.new()
	_liquid_mat.shader = LIQUID_SHADER
	_liquid_mat.set_shader_parameter("waves_noise", noise_tex)
	_liquid_mat.set_shader_parameter("layer_height", layer_height)
	_liquid_mat.set_shader_parameter("tube_height", tube_height)
	var liquid := MeshInstance3D.new()
	liquid.name = "TubeLiquid"
	liquid.mesh = mesh
	liquid.material_override = _liquid_mat
	liquid.position = _ingredient_slots.position + Vector3(0.0, tube_height * 0.5, 0.0)
	add_child(liquid)
	_refresh_ingredient_display()



func discard_coffee() -> void:
	# in case we somehow accidentally get more than one cup
	for cup: CoffeeCup in get_tree().get_nodes_in_group("pickable_cups"):
		cup.empty()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset_cup"):
		discard_coffee();
	
	if event.is_action_pressed("discard_ingredients"):
		_clear_ingredients();


# coffee streamm shittttt

# averages the average ingredient color lol
func _average_ingredient_color() -> Color:
	if _loaded_ingredients.is_empty():
		return Color(0.24, 0.13, 0.06)
	var total := Color(0, 0, 0)
	for ingredient_id: String in _loaded_ingredients:
		total += CoffeeRecipe.color_of(ingredient_id)
	return total / float(_loaded_ingredients.size())


# func to handle the schnozz pouring into the cup
func _brew_stream(color: Color) -> void:
	var top: Vector3 = _nozzle.position
	var bottom_y: float = _cup_slot_marker.position.y + 0.07  # roughly the cup's rim
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.01
	mesh.bottom_radius = 0.01
	mesh.height = top.y - bottom_y
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	var stream := MeshInstance3D.new()
	stream.mesh = mesh
	stream.material_override = mat
	stream.position = Vector3(top.x, (top.y + bottom_y) * 0.5, top.z)
	add_child(stream)
	get_tree().create_timer(brew_stream_time).timeout.connect(stream.queue_free)
