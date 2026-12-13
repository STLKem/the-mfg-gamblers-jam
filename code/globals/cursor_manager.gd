extends Node

var cursor_offset: Vector2 = Vector2(5,3)

@onready var cursor : Dictionary = {
	"normal" = preload("uid://cs3ycdlsd4k7j"),
	"hover" = preload("uid://bwpkotc2u8qk"),
}
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_custom_mouse_cursor(cursor["normal"],Input.CURSOR_ARROW, cursor_offset)
	Input.set_custom_mouse_cursor(preload("uid://bwpkotc2u8qk"),
	Input.CursorShape.CURSOR_POINTING_HAND, cursor_offset)
	Input.set_custom_mouse_cursor(cursor["hover"],
	Input.CURSOR_IBEAM, cursor_offset)
