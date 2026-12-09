extends Node3D

# Sets up the cafe test scene and spawns customers.

const TRIAL_NPC_SCENE := preload("res://code/entities/trial_npc/trial_npc.tscn")

@onready var _camera_movement: CameraMovement = $CameraMovement
@onready var _front_marker: Marker3D = $CameraAngles/FrontMarker
@onready var _machine_marker: Marker3D = $CameraAngles/MachineMarker
@onready var _npc_spawn: Marker3D = $NpcSpawnPoint
@onready var _order_board: OrderBoard = $OrderBoard


func _ready() -> void:
	_camera_movement.front_marker = _front_marker
	_camera_movement.machine_marker = _machine_marker
	_camera_movement.snap_to_angle(CameraMovement.Angle.FRONT)

	_order_board.bind_camera(_camera_movement)
	GlobalSignals.request_next_npc.connect(_on_request_next_npc)

	_spawn_npc()


func _on_request_next_npc() -> void:
	# Wait a frame so the old npc can free first.
	call_deferred("_spawn_npc")


func _spawn_npc() -> void:
	if _find_active_npc() != null:
		return

	var npc := TRIAL_NPC_SCENE.instantiate() as TrialNpc
	add_child(npc)
	npc.global_transform = _npc_spawn.global_transform


func _find_active_npc() -> TrialNpc:
	for node in get_tree().get_nodes_in_group("trial_npc"):
		if node is TrialNpc and is_instance_valid(node) and not node.is_queued_for_deletion():
			return node as TrialNpc
	return null
