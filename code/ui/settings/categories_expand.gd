extends Control

@onready var gameplay_category: VBoxContainer = $GameplayCategory
@onready var accessebillity_category: VBoxContainer = $AccessebillityCategory
@onready var sound_category: VBoxContainer = $SoundCategory
@onready var graphics_category: VBoxContainer = $GraphicsCategory
@onready var controls_category: VBoxContainer = $ControlsCategory

var categories: Array


func _ready() -> void:
	categories = [gameplay_category, accessebillity_category, sound_category, graphics_category, controls_category]
	category_change(0)

func category_change(cat):
	for i in categories:
		if i == categories[cat]:
			i.visible = true
		else:
			i.visible = false


func _on_gameplay_pressed() -> void:
	category_change(0)

func _on_accessebillity_pressed() -> void:
	category_change(1)


func _on_sound_pressed() -> void:
	category_change(2)


func _on_graphics_pressed() -> void:
	category_change(3)


func _on_controls_pressed() -> void:
	category_change(4)
