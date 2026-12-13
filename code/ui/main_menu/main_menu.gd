extends Control

class_name MainMenu

@export var parallaxStrength: float = 15
@export var parallaxSmoothness: float = 5

@onready var background = $parallaxBG
@onready var gameLogo = $gameLogo
@onready var quit_button: TextureButton = $quitButton

signal start_button_pressed
signal settings_button_pressed
signal credits_button_pressed


var baseScale: Vector2
var originalPosition: Vector2
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	originalPosition = background.position
	baseScale = gameLogo.scale
	gameLogo.pivot_offset = gameLogo.size / 2
	gameLogo.position -= gameLogo.size / 2 * (1.0 - baseScale.x)
	breathing_tween()
	
	AudioManager.play(AudioManager.Sounds.main_menu)

	$startButton.pressed.connect(_start_pressed)
	$optionsButton.pressed.connect(_options_pressed)
	$creditsButton.pressed.connect(_credits_pressed)
	quit_button.pressed.connect(_quit_pressed)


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
