extends Button

var state_changed: Signal

var state: int = -1:
	set(value):
		if value == -1:
			circle.visible = false
			cross.visible = false
		else:
			circle.visible = value
			cross.visible = not value
		state = value
		state_changed.emit()

@onready var circle: TextureRect = $Circle
@onready var cross: TextureRect = $Cross

func _ready() -> void:
	circle.visible = false
	cross.visible = false

func get_label():
	return self.text

func set_label(value: String):
	self.text = value

func get_state():
	return self.state

func set_state(value: int):
	if value in range(-1, 2):
		self.state = value

func _on_pressed() -> void:
	if state == -1:
		state = 1
	else:
		state -= 1
