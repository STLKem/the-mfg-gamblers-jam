extends MeshInstance3D

@onready var current_mat: StandardMaterial3D = mesh.surface_get_material(1)
@export var offset_step : Vector3 = Vector3(0.233,0.169,0)

func _ready() -> void:
	
	current_mat.uv2_offset = Vector3(0,0,0)

func _change_screen(coffee_index: int):
	
	current_mat.uv1_offset = offset_step * Vector3(coffee_index % 2,coffee_index / 2, 0)
