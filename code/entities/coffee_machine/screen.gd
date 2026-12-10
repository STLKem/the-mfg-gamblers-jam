extends MeshInstance3D

var mat: StandardMaterial3D = StandardMaterial3D.new()
var texture: AtlasTexture = AtlasTexture.new()
var original_rect: Rect2 = Rect2(0,0,189,189)
func _ready() -> void:
	texture.atlas = preload("uid://c36okpjkdoii8")
	texture.region = original_rect
	mat.albedo_texture = texture
	set_surface_override_material(1,mat)
	


func _change_screen(coffee_index: int):

	texture.region.position = original_rect.size * Vector2(coffee_index % 2,coffee_index / 2)
	mat.albedo_texture = texture
	set_surface_override_material(1,mat)
