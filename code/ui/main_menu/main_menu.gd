extends Control

class_name MainMenu

@export var parallaxStrength: float = 15
@export var parallaxSmoothness: float = 5

@onready var background: TextureRect = $parallaxBG
@onready var gameLogo = $gameLogo
@onready var quit_button: TextureButton = $quitButton

signal start_button_pressed
signal settings_button_pressed
signal credits_button_pressed


var baseScale: Vector2
var originalPosition: Vector2
var _base_center_nodes: Dictionary = {}
var _base_bottom_left_nodes: Dictionary = {}
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for node: Control in [$startButton, $optionsButton, $creditsButton, $quitButton]:
		_base_center_nodes[node] = node.position
	for node: Control in [$aGameBy, $teamLogo]:
		_base_bottom_left_nodes[node] = node.position
	_update_layout()
	if get_viewport() != null:
		get_viewport().size_changed.connect(_update_layout)
	baseScale = gameLogo.scale
	gameLogo.pivot_offset = gameLogo.size / 2
	gameLogo.position -= gameLogo.size / 2 * (1.0 - baseScale.x)
	breathing_tween()
	
	AudioManager.play(AudioManager.Sounds.main_menu)

	$startButton.pressed.connect(_start_pressed)
	$optionsButton.pressed.connect(_options_pressed)
	$creditsButton.pressed.connect(_credits_pressed)
	quit_button.pressed.connect(_quit_pressed)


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

	var center_offset := (screen_size - Vector2(1920.0, 1080.0)) * 0.5
	for node: Control in _base_center_nodes:
		node.position = (_base_center_nodes[node] as Vector2) + center_offset

	var bottom_offset := Vector2(0.0, screen_size.y - 1080.0)
	for node: Control in _base_bottom_left_nodes:
		node.position = (_base_bottom_left_nodes[node] as Vector2) + bottom_offset


# Called every frame. 'delta' is the elapsed time since the previous frame.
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

func breathing_tween():
	var peak = baseScale * 1.05
	gameLogo.scale = peak
	var tween = create_tween().set_loops()
	tween.tween_property(gameLogo, "scale", baseScale, 1.0)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(gameLogo, "scale", peak, 1.0)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _start_pressed() -> void:
	print("we pressed start or wtf")
	start_button_pressed.emit()

func _options_pressed() -> void:
	print("we pressed options or wtf")
	settings_button_pressed.emit()

func _credits_pressed() -> void:
	print("we pressed credits or wtf")
	credits_button_pressed.emit()

func _quit_pressed() -> void:
	get_tree().quit()
