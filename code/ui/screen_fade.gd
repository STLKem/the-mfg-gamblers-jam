extends CanvasLayer

@onready var screen_fade = $ScreenFade

var tween: Tween

func _ready() -> void:
	layer = 100 # can be changed

func fade_out(duration: float = 0.5) -> Signal:
	return fade(1.0, duration)

func fade_in(duration: float = 0.5) -> Signal:
	return fade(0.0, duration)

func fade(alpha: float, duration: float) -> Signal:
	# stop tween if the screen is fading
	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(screen_fade, "modulate:a", alpha, duration)
	
	# if something wants to check when its done fading
	return tween.finished
