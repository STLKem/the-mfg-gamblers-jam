extends InteractableComponent

class_name InteractableButtonComponent

signal button_pressed(button_number: int)

@export var button_number: int

var _glow_mat: StandardMaterial3D
var _pulse_time: float = 0.0
var _boosted: bool = false


func _ready() -> void:
	add_to_group(GlobalConstants.COFFEE_BUTTONS_GROUP)
	if button_number == 0 and GlobalSignals != null and not GlobalSignals.all_npcs_served.is_connected(_on_all_npcs_served):
		GlobalSignals.all_npcs_served.connect(_on_all_npcs_served)
	call_deferred("_setup_glow")


func interact() -> void:
	button_pressed.emit(button_number)


func get_display_name() -> String:
	match button_number:
		0:
			return "Time loop"
		1:
			return "Temperature"
		2:
			return "Previous coffee"
		3:
			return "Next coffee"
		4:
			return "Brew"
		_:
			return "Button"


func _on_all_npcs_served() -> void:
	if button_number == 0:
		_boosted = true


func _setup_glow() -> void:
	var machine := get_parent()
	if machine == null:
		return
	var target_path := ""
	match button_number:
		0:
			target_path = "CoffeLeverglb"
		1:
			target_path = "Main_body/Temperature_gauge"
		2:
			target_path = "CoffeButtonLeft"
		3:
			target_path = "CoffeButtonRight"
		4:
			target_path = "CoffeButton"
	if target_path.is_empty():
		return
	var target := machine.get_node_or_null(target_path)
	if target == null:
		return

	_glow_mat = StandardMaterial3D.new()
	_glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glow_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_glow_mat.albedo_color = Color(1.0, 0.88, 0.45, 0.08)

	_apply_overlay_recursive(target)


func _apply_overlay_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.name == "HoverGlow":
			# helper mesh that exists only to glow: the glow is its whole material
			mesh_node.material_override = _glow_mat
		else:
			mesh_node.material_overlay = _glow_mat
	for child in node.get_children():
		_apply_overlay_recursive(child)


func _process(delta: float) -> void:
	if _glow_mat == null:
		return
	if button_number == 0 and not _boosted:
		_glow_mat.albedo_color = Color(1.0, 0.9, 0.55, 0.0)
		return
	var is_boosted := _boosted
	if button_number == 4:
		var machine := get_parent() as CoffeeMachine
		if machine != null and machine.has_cup() and machine.get_loaded_ingredient_count() > 0:
			is_boosted = true
	var speed := 4.5 if is_boosted else 2.2
	_pulse_time += delta * speed
	var t := 0.5 + 0.5 * sin(_pulse_time + float(button_number) * 0.7)
	var min_alpha := 0.14 if is_boosted else 0.10
	var max_alpha := 0.58 if is_boosted else 0.32
	var alpha := lerpf(min_alpha, max_alpha, t)

	# solid highlight while the mouse is on this button
	var camera := get_tree().get_first_node_in_group("camera_movement") as CameraMovement
	if camera != null and camera.get_hover_object() == self:
		alpha = 0.7

	var tint := Color(1.0, 0.82, 0.35) if is_boosted else Color(1.0, 0.9, 0.55)
	_glow_mat.albedo_color = Color(tint, alpha)
