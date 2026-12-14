extends Node

## Pulses the parent CanvasItem so it reads as clickable.

@export var pulse_min: float = 0.82
@export var pulse_max: float = 1.18
@export var pulse_seconds: float = 1.1
@export var auto_start: bool = true
@export var glow_tint: Color = Color.WHITE

var _target: CanvasItem
var _tween: Tween


func _ready() -> void:
	_target = get_parent() as CanvasItem
	if _target == null:
		return
	if auto_start:
		start_pulse()


func start_pulse() -> void:
	if _target == null:
		return
	if _tween != null:
		_tween.kill()
	var max_color := Color(pulse_max * glow_tint.r, pulse_max * glow_tint.g, pulse_max * glow_tint.b, 1.0)
	var min_color := Color(pulse_min, pulse_min, pulse_min, 1.0)
	_target.modulate = max_color
	_tween = create_tween()
	_tween.set_loops()
	_tween.set_trans(Tween.TRANS_SINE)
	_tween.set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_target, "modulate", min_color, pulse_seconds)
	_tween.tween_property(_target, "modulate", max_color, pulse_seconds)


func stop_pulse() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	if _target != null:
		_target.modulate = Color.WHITE
