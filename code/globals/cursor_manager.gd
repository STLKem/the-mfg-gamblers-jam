extends Node


const CURSOR_NORMAL: Texture2D = preload("uid://cs3ycdlsd4k7j")
const CURSOR_HOVER: Texture2D = preload("uid://bwpkotc2u8qk")
const CURSOR_CLICK: Texture2D = preload("res://assets/2D/cursor_click.png")

var cursor_offset: Vector2 = Vector2(5, 3)



func _ready() -> void:
	# keep working while the game is paused, or a release in the pause menu is missed
	process_mode = Node.PROCESS_MODE_ALWAYS
	_apply_cursors(false)


func _input(event: InputEvent) -> void:
	var mouse_event := event as InputEventMouseButton
	if mouse_event != null and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		_apply_cursors(mouse_event.pressed)


func _apply_cursors(clicking: bool) -> void:
	var normal: Texture2D = CURSOR_CLICK if clicking else CURSOR_NORMAL
	var hover: Texture2D = CURSOR_CLICK if clicking else CURSOR_HOVER
	Input.set_custom_mouse_cursor(normal, Input.CURSOR_ARROW, cursor_offset)
	Input.set_custom_mouse_cursor(hover, Input.CURSOR_POINTING_HAND, cursor_offset)
	Input.set_custom_mouse_cursor(hover, Input.CURSOR_IBEAM, cursor_offset)
