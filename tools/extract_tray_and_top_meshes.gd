extends SceneTree

## Re-extract Tray/Top ArrayMeshes from GLBs into assets/models/tray_meshes/*.tres
## Run:
##   Godot --headless --path <project> --script res://tools/extract_tray_and_top_meshes.gd


func _initialize() -> void:
	var jobs: Array[Dictionary] = [
		{"src": "res://assets/models/TrayCookie.glb", "dst": "res://assets/models/tray_meshes/tray_cookie_mesh.tres"},
		{"src": "res://assets/models/TrayCinnamon.glb", "dst": "res://assets/models/tray_meshes/tray_cinnamon_mesh.tres"},
		{"src": "res://assets/models/TrayMarshmallows.glb", "dst": "res://assets/models/tray_meshes/tray_marshmallows_mesh.tres"},
		{"src": "res://assets/models/TrayCream.glb", "dst": "res://assets/models/tray_meshes/tray_cream_mesh.tres"},
		{"src": "res://assets/models/TopCookie.glb", "dst": "res://assets/models/tray_meshes/top_cookie_mesh.tres"},
		{"src": "res://assets/models/TopCinnamon.glb", "dst": "res://assets/models/tray_meshes/top_cinnamon_mesh.tres"},
		{"src": "res://assets/models/TopMarshmallows.glb", "dst": "res://assets/models/tray_meshes/top_marshmallows_mesh.tres"},
		{"src": "res://assets/models/TopCream.glb", "dst": "res://assets/models/tray_meshes/top_cream_mesh.tres"},
	]
	DirAccess.make_dir_recursive_absolute("res://assets/models/tray_meshes")
	for job in jobs:
		var packed: PackedScene = load(job.src) as PackedScene
		if packed == null:
			push_error("Failed to load %s" % job.src)
			continue
		var root: Node = packed.instantiate()
		var mesh_inst := _find_mesh(root)
		if mesh_inst == null or mesh_inst.mesh == null:
			push_error("No mesh in %s" % job.src)
			root.free()
			continue
		var err := ResourceSaver.save(mesh_inst.mesh, job.dst)
		print(
			"Saved %s from %s scale=%s pos=%s err=%s"
			% [job.dst, job.src, mesh_inst.scale, mesh_inst.position, err]
		)
		root.free()
	quit()


func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh(child)
		if found != null:
			return found
	return null
