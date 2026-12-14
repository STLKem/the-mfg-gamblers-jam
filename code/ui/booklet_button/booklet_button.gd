extends TextureButton

@onready var _clickable_glow: Node = $ClickableGlow


func _ready() -> void:
	stop_notify()


func notify() -> void:
	if _clickable_glow != null and _clickable_glow.has_method("start_pulse"):
		_clickable_glow.call("start_pulse")


func stop_notify() -> void:
	if _clickable_glow != null and _clickable_glow.has_method("stop_pulse"):
		_clickable_glow.call("stop_pulse")


func hide_button() -> void:
	hide()


func show_button() -> void:
	show()
