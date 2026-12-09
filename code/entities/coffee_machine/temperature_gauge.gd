extends MeshInstance3D

var temp: int = 0
@onready var needle: MeshInstance3D = $Gauge_needle

## 0..max_temp inclusive → cold/room/hot when max_temp=2
@export var max_temp: int = 2
@export var needle_step: float = 120.0
@export var tween_time: float = 0.5


func raise_temp() -> int:
	if temp >= max_temp:
		temp = 0
	else:
		temp += 1
	move_needle(temp)
	return temp


func set_temp(value: int) -> void:
	temp = clampi(value, 0, max_temp)
	move_needle(temp)


func move_needle(temp_value: int) -> void:
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	if temp_value == 0:
		tween.set_trans(Tween.TRANS_BOUNCE)
	else:
		tween.set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(needle, "rotation_degrees", Vector3(0, 0, -needle_step * temp_value), tween_time)
