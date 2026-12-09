extends Button

var state: int = -1:
	set(value):
		if value == -1:
			circle.visible = false
			cross.visible = false
		else:
			circle.visible = value
			cross.visible = not value
		state = value

@onready var circle: TextureRect = $Circle
@onready var cross: TextureRect = $Cross

func _ready() -> void:
	circle.visible = false
	cross.visible = false

func _on_pressed() -> void:
	if state == -1:
		state = 1
	else:
		state = not state
