extends VideoStreamPlayer

const SKIP_HOLD_SECONDS: float = 1.0

var _held_buttons: Dictionary = {}

func _input(event: InputEvent) -> void:
	if not is_playing() or paused:
		return

	if event is InputEventKey and event.echo:
		return

	var button_id := _get_button_id(event)
	if button_id.is_empty():
		return

	if event.is_pressed():
		if not _held_buttons.has(button_id):
			_held_buttons[button_id] = 0.0
	else:
		_held_buttons.erase(button_id)

	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not is_playing() or paused:
		_held_buttons.clear()
		return

	for button_id in _held_buttons.keys():
		var held_seconds: float = float(_held_buttons[button_id]) + delta
		_held_buttons[button_id] = held_seconds
		if held_seconds >= SKIP_HOLD_SECONDS:
			_held_buttons.clear()
			stop()
			finished.emit()
			return


func _get_button_id(event: InputEvent) -> String:
	if event is InputEventKey:
		return "key:%d:%d" % [event.device, event.physical_keycode]
	if event is InputEventMouseButton:
		return "mouse:%d:%d" % [event.device, event.button_index]
	if event is InputEventJoypadButton:
		return "joypad:%d:%d" % [event.device, event.button_index]
	if event is InputEventScreenTouch:
		return "touch:%d:%d" % [event.device, event.index]
	return ""
