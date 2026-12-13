extends MeshInstance3D

const ICON_DIR := "res://assets/Texture/Coffee_machine_screen_icons/"

## One icon per coffee base, in the same order as CoffeeRecipe.BASE
var _icons: Array[Texture2D] = []

@onready var _mat: ShaderMaterial = mesh.surface_get_material(0)


func _ready() -> void:
	for base_name in CoffeeRecipe.BASE:
		var icon := load(ICON_DIR + base_name + ".png") as Texture2D
		if icon != null:
			_icons.append(icon)
	_change_screen(0)


func _change_screen(coffee_index: int) -> void:
	if coffee_index < 0 or coffee_index >= _icons.size():
		return
	if _mat != null:
		_mat.set_shader_parameter("tex", _icons[coffee_index])
