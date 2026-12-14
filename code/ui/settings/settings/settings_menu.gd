class_name SettingsMenu
extends Control

signal exit_pressed

@onready var exit_button: Button = %exitButton
@onready var reset_button: Button = %resetButton
@onready var categories_expand: CategoriesExpand = $HBoxContainer/CategoriesExpand
@onready var background: TextureRect = $parallaxBG

@export var parallaxStrength: float = 15
@export var parallaxSmoothness: float = 5

var originalPosition: Vector2

func _ready() -> void:
	exit_button.pressed.connect(_on_exit_button_pressed)
	reset_button.pressed.connect(_on_reset_button_pressed)
	SettingsManager.settings_reset.connect(_refresh_categories)


func _on_exit_button_pressed() -> void:
	exit_pressed.emit()


func _on_reset_button_pressed() -> void:
	SettingsManager.reset_to_defaults()


func _refresh_categories() -> void:
	for category in categories_expand.get_children():
		if category.has_method("refresh_settings"):
			category.refresh_settings()

func _process(delta: float) -> void:
	var screenSize = get_viewport_rect().size
	var mouse = get_global_mouse_position()
	var mouseOffset = (mouse - screenSize / 2.0) / (screenSize / 2.0)
	var targetPosition = originalPosition - mouseOffset * parallaxStrength
	var weight = 1.0 - exp(-parallaxSmoothness * delta)
	
	background.position = background.position.lerp(
	targetPosition,
	weight
	)


func _update_layout() -> void:
	if background == null or get_viewport() == null:
		return
	var screen_size: Vector2 = get_viewport_rect().size
	var tex_size: Vector2 = background.size
	if tex_size.x > 0.0 and tex_size.y > 0.0:
		var margin := parallaxStrength * 2.0 + 16.0
		var needed := screen_size + Vector2(margin, margin)
		var cover_scale := maxf(needed.x / tex_size.x, needed.y / tex_size.y)
		background.scale = Vector2(cover_scale, cover_scale)
		originalPosition = (screen_size - tex_size * cover_scale) * 0.5
		background.position = originalPosition
