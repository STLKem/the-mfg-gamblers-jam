extends HBoxContainer

signal state_changed

var buttons_selected: int = 0:
	set(value):
		if self.buttons_selected == value:
			return
		
		var limit_reached = (value >= self.current_day)
		for button in self.button_array:
			if button.get_state() == -1:
				button.disabled = limit_reached
			else:
				button.disabled = false
		buttons_selected = value

var button_array: Array[Button] = []

@export var current_day: int = 1:
	set(value):
		for button in self.button_array:
			button.disabled = false
		current_day = value
@export var text: String = 'Person'

@onready var name_texture: TextureRect = $NameTexture
@onready var button_container: GridContainer = $ButtonContainer

var image_names = {
	"Georgia": load("res://assets/2D/UI/markdownbook/nameDrawingGPT.png"),
	"Virgil": load("res://assets/2D/UI/markdownbook/nameDrawingVirgil.png"),
	"Liza": load("res://assets/2D/UI/markdownbook/nameDrawingLiza.png"),
	"Vivienne": load("res://assets/2D/UI/markdownbook/nameDrawingVivienne.png"),
	"Gemma & Nile": load("res://assets/2D/UI/markdownbook/nameDrawingGemmaNale.png"),
	"Lady Diva Sabrina": load("res://assets/2D/UI/markdownbook/nameDrawingDivaSabrina.png"),
	"Gromuthar": load("res://assets/2D/UI/markdownbook/nameDrawingGromuthar.png"),
	"Philippe": load("res://assets/2D/UI/markdownbook/nameDrawingPhilippe.png")
}


func upd_clue(time_period: GlobalConstants.TimePeriod, oknumberrr):
	var cleunnmumber =0
	if time_period == GlobalConstants.TimePeriod.FUTURE:
		cleunnmumber = 4
	
	var taipenchat = 0
	for i in self.button_container.get_children():
		taipenchat += 1
		i.get_node("ClueTexture").texture = load("res://assets/2D/UI/markdownbook/clue" + str(cleunnmumber + taipenchat) + ".png")

func _ready() -> void:
	# self.name_label.text = self.text
	
	for row in self.button_container.get_children():
		for child in row.get_children():
			if child is Button:
				child.state_changed = state_changed
				self.button_array.append(child)

## sets the text on given label
func set_label(value: String):
	self.name_texture.texture = image_names[value]
	# self.text = value
	pass

## sets the current day to value > 0
func set_day(value: int) -> void:
	if value > 0:
		self.current_day = value

## sets given array of size 4 as labels for each button row
func set_button_labels(values: Array[String]) -> void:
	var rows := self.button_container.get_children()
	if len(values) != len(rows):
		return
	
	for i in range(len(rows)):
		# var row_label: Label = rows[i].get_node("Label")
		# row_label.text = values[i]
		pass

func _on_state_changed() -> void:
	var have_state = 0
	for button in self.button_array:
		if button.get_state() in [0, 1]:
			have_state += 1
	self.buttons_selected = have_state

## resets all button states to be unselected
func reset_states() -> void:
	for button in self.button_array:
		button.set_state(-1)

## compares given array of size 4 to state of each button.
## indexes [0, 1] are top, indexes [2, 3] are bottom
func compare_to_key(key: Array) -> bool:
	if len(key) != len(self.button_array):
		return false
	
	for i in range(len(self.button_array)):
		if self.button_array.get(i).get_state() != int(key.get(i)):
			return false
	return true
