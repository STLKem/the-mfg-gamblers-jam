extends CanvasLayer

class_name ScreenFade

@onready var screen_fade = $ScreenFade

signal fade_out_finished
signal fade_in_finished

var tween: Tween

func _ready() -> void:
	layer = 100 # can be changed

# TODO: change this to not retun signal
# fix every piece of code that awaits for this function
func fade_out(duration: float = 0.5) -> Signal:
	var sig = fade(1.0, duration)
	sig.connect(fade_out_finished.emit)
	
	return sig

# TODO: change this to not return signal
# fix whatever
func fade_in(duration: float = 0.5) -> Signal:
	var sig = fade(0.0, duration)
	sig.connect(fade_in_finished.emit)
	
	return sig

func fade(alpha: float, duration: float) -> Signal:
	# stop tween if the screen is fading
	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(screen_fade, "modulate:a", alpha, duration)
	
	# if something wants to check when its done fading
	return tween.finished
