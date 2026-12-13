class_name CategoriesExpand
extends Control

@onready var gameplay_category: VBoxContainer = $GameplayCategory
@onready var accessebillity_category: VBoxContainer = $AccessebillityCategory
@onready var sound_category: VBoxContainer = $SoundCategory
@onready var graphics_category: VBoxContainer = $GraphicsCategory

var categories: Array[Control] = []


func _ready() -> void:
	categories = [gameplay_category, accessebillity_category, sound_category, graphics_category]
	category_change(0)

func category_change(category_index: int) -> void:
	if category_index < 0 or category_index >= categories.size():
		push_error("Invalid settings category index: %d" % category_index)
		return
	for index in range(categories.size()):
		categories[index].visible = index == category_index

func _on_gameplay_pressed() -> void:
	category_change(0)

func _on_accessebillity_pressed() -> void:
	category_change(1)


func _on_sound_pressed() -> void:
	category_change(2)


func _on_graphics_pressed() -> void:
	category_change(3)
