extends Node3D

# Wires the two camera markers into CameraMovement.

@onready var _camera_movement: CameraMovement = $CameraMovement
@onready var _front_marker: Marker3D = $CameraAngles/FrontMarker
@onready var _machine_marker: Marker3D = $CameraAngles/MachineMarker


func _ready() -> void:
	_camera_movement.front_marker = _front_marker
	_camera_movement.machine_marker = _machine_marker
	_camera_movement.snap_to_angle(CameraMovement.Angle.FRONT)
