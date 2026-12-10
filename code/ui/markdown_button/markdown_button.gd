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

# returns text of button
func get_label() -> String:
	return self.text

# sets text of button to value
func set_label(value: String) -> void:
	self.text = value

## returns state of button in [-1, 0, 1].
## -1 is unselected, 0 is false selected, 1 is true selected
func get_state() -> int:
	return self.state

## sets state of button to given value in [-1, 0, 1].
## -1 is unselected, 0 is false selected, 1 is true selected
func set_state(value: int) -> void:
	if self.disabled:
		return
	
	if value in range(-1, 2):
		self.state = value

func _on_pressed() -> void:
	if state == -1:
		state = 1
	else:
		state -= 1
