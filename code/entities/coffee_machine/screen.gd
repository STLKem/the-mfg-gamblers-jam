extends MeshInstance3D

var mat: StandardMaterial3D = StandardMaterial3D.new()


#Just for testing, needs to be changed to image texture for direct asignement

func _change_screen(new_image: Color):
	print("añlsdkgjañsldgj")
	#mat.albedo_texture = new_image
	mat.albedo_color = new_image
	set_surface_override_material(1,mat)
