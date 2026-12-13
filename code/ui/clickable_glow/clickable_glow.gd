extends Node

## Pulses the parent CanvasItem so it reads as clickable.

@export var pulse_min: float = 0.82
@export var pulse_max: float = 1.18
@export var pulse_seconds: float = 1.1

var _target: CanvasItem
var _tween: Tween


func _ready() -> void:
	_target = get_parent() as CanvasItem
	if _target == null:
		return
	_start_pulse()


func _start_pulse() -> void:
	if _target == null:
		return
	if _tween != null:
		_tween.kill()
	_target.modulate = Color(pulse_max, pulse_max, pulse_max, 1.0)
	_tween = create_tween()
	_tween.set_loops()
	_tween.set_trans(Tween.TRANS_SINE)
	_tween.set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_target, "modulate", Color(pulse_min, pulse_min, pulse_min, 1.0), pulse_seconds)
	_tween.tween_property(_target, "modulate", Color(pulse_max, pulse_max, pulse_max, 1.0), pulse_seconds)
