extends HBoxContainer

class_name MarkdownPanel

signal state_changed
signal mouse_entered_panel(panel: MarkdownPanel)
signal mouse_exited_panel(panel: MarkdownPanel)

var buttons_selected: int = 0:
	set(value):
		if self.buttons_selected == value:
			return

		buttons_selected = value
		_update_button_availability()

var button_array: Array[TextureButton] = []

@export var current_day: int = 1:
	set(value):
		current_day = clampi(value, 1, 4)
		_update_button_availability()
@export var text: String = 'Person'

@onready var name_texture: TextureRect = $NameTexture
@onready var name_texture2: TextureRect = $NameTexture2
@onready var button_container: GridContainer = $ButtonContainer

var image_names: Dictionary[String, Texture2D] = {
	"Georgia": load("res://assets/2D/UI/markdownbook/nameDrawingGPT.png"),
	"Virgil": load("res://assets/2D/UI/markdownbook/nameDrawingVirgil.png"),
	"Liza": load("res://assets/2D/UI/markdownbook/nameDrawingLiza.png"),
	"Vivienne": load("res://assets/2D/UI/markdownbook/nameDrawingVivienne.png"),
	"Gemma & Nile": load("res://assets/2D/UI/markdownbook/nameDrawingGemmaNale.png"),
	"Lady Diva Sabrina": load("res://assets/2D/UI/markdownbook/nameDrawingDivaSabrina.png"),
	"Gromuthar": load("res://assets/2D/UI/markdownbook/nameDrawingGromuthar.png"),
	"Philippe": load("res://assets/2D/UI/markdownbook/nameDrawingPhilippe.png")
}

var current_name: String = ""

func upd_clue(time_period: GlobalConstants.TimePeriod) -> void:
	var is_sixty_s: bool = time_period == GlobalConstants.TimePeriod.SIXTY_S
	for row in self.button_container.get_children():
		var clue_texture: TextureRect = row.get_node("ClueTexture") as TextureRect
		var clue_texture2: TextureRect = row.get_node("ClueTexture2") as TextureRect
		clue_texture.visible = is_sixty_s
		clue_texture2.visible = not is_sixty_s

func _ready() -> void:
	# self.name_label.text = self.text
	
	name_texture.mouse_entered.connect(_on_mouse_entered)
	name_texture.mouse_exited.connect(_on_mouse_exited)
	name_texture2.mouse_entered.connect(_on_mouse_entered)
	name_texture2.mouse_exited.connect(_on_mouse_exited)
	
	for row in self.button_container.get_children():
		for child in row.get_children():
			if child is TextureButton and child.has_method("get_state") and child.has_method("set_state"):
				var button: TextureButton = child
				button.set("state_changed", state_changed)
				self.button_array.append(button)

	_update_button_availability()

## Sets the name image and visible variant for the current period.
func set_label(value: String, time_period: GlobalConstants.TimePeriod) -> void:
	current_name = value
	var is_sixty_s: bool = time_period == GlobalConstants.TimePeriod.SIXTY_S
	self.name_texture.visible = is_sixty_s
	self.name_texture2.visible = not is_sixty_s
	if is_sixty_s:
		self.name_texture.texture = image_names[value]
	# self.text = value

## sets the current day to value > 0
func set_day(value: int) -> void:
	if value > 0:
		self.current_day = value

func _update_button_availability() -> void:
	var limit_reached: bool = self.buttons_selected >= self.current_day
	for button in self.button_array:
		button.disabled = limit_reached and int(button.call("get_state")) == -1

## sets given array of size 4 as labels for each button row
func set_button_labels(values: Array[String]) -> void:
	var rows := self.button_container.get_children()
	if len(values) != len(rows):
		return
	
	for i in range(len(rows)):
		# var row_label: Label = rows[i].get_node("Label")
		# row_label.text = values[i]
		pass

func _on_mouse_entered() -> void:
	mouse_entered_panel.emit(self)

func _on_mouse_exited() -> void:
	mouse_exited_panel.emit(self)

func _on_state_changed() -> void:
	var have_state = 0
	for button in self.button_array:
		if int(button.call("get_state")) in [0, 1]:
			have_state += 1
	self.buttons_selected = have_state

## resets all button states to be unselected
func reset_states() -> void:
	for button in self.button_array:
		button.call("set_state", -1)

## compares given array of size 4 to state of each button.
## indexes [0, 1] are top, indexes [2, 3] are bottom
func compare_to_key(key: Array) -> bool:
	if len(key) != len(self.button_array):
		return false
	
	for i in range(len(self.button_array)):
		if int(self.button_array.get(i).call("get_state")) != int(key.get(i)):
			return false
	return true
