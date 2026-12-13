extends Control

class_name LinkedImages

signal all_images_shown

@export var image_textures: Array[Texture2D] = []
@export_multiline var rules_text: String = ""

@onready var center_container: CenterContainer = $CenterContainer
@onready var texture_button: TextureButton = $CenterContainer/TextureButton
@onready var rules_panel: PanelContainer = $RulesPanel
@onready var rules_label: Label = $RulesPanel/Margin/VBox/RulesLabel
@onready var rules_continue: Button = $RulesPanel/Margin/VBox/ContinueButton

var _current_image_index: int = 0
var _showing_rules: bool = false

func _ready() -> void:
	texture_button.pressed.connect(_on_button_pressed)
	rules_continue.pressed.connect(_on_rules_continue_pressed)
	rules_panel.hide()
	if not rules_text.is_empty():
		rules_label.text = rules_text
	
	_show_next_texture()
	
	self.draw.connect(_on_shown)
	self.hidden.connect(_on_hidden)

func _on_shown() -> void:
	print("shit shown, ", name)

func _on_hidden() -> void:
	print("shit hidden, ", name)

func _on_button_pressed() -> void:
	print("button pressed")
	_show_next_texture()


func reset() -> void:
	_current_image_index = 0
	_showing_rules = false
	center_container.hide()
	rules_panel.hide()
	_show_next_texture()


func _show_next_texture() -> void:
	if _current_image_index >= image_textures.size():
		_try_show_rules()
		return
	
	var texture: Texture2D = image_textures.get(_current_image_index)
	if texture != null:
		texture_button.texture_normal = texture
		center_container.visible = true
	_current_image_index += 1


func _try_show_rules() -> void:
	center_container.visible = false
	if rules_text.is_empty() or _showing_rules:
		rules_panel.hide()
		all_images_shown.emit()
		return
	_showing_rules = true
	rules_label.text = rules_text
	rules_panel.show()


func _on_rules_continue_pressed() -> void:
	rules_panel.hide()
	all_images_shown.emit()
