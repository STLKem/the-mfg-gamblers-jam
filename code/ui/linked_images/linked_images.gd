extends Control

class_name LinkedImages

signal all_images_shown

@export var image_textures: Array[Texture2D] = []

@onready var center_container: CenterContainer = $CenterContainer
@onready var texture_button: TextureButton = $CenterContainer/TextureButton

var _current_image_index: int = 0

func _ready() -> void:
	texture_button.pressed.connect(_on_button_pressed)
	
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
	center_container.hide()
	_show_next_texture()


func _show_next_texture() -> void:
	if _current_image_index >= image_textures.size():
		all_images_shown.emit()
		center_container.visible = false
		return
	
	var texture: Texture2D = image_textures.get(_current_image_index)
	if texture != null:
		texture_button.texture_normal = texture
		center_container.visible = true
	_current_image_index += 1
