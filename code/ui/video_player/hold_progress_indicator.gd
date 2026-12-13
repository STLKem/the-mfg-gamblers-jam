extends Control

var progress: float = 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()


func _on_hold_progress_changed(value: float, is_holding: bool) -> void:
	progress = value
	visible = is_holding


func _draw() -> void:
	var radius := minf(size.x, size.y) * 0.5 - 3.0
	if radius <= 0.0:
		return

	var center := size * 0.5
	var start_angle := -PI * 0.5
	draw_arc(center, radius, start_angle, start_angle + TAU, 32, Color(0.0, 0.0, 0.0, 0.65), 5.0)
	if progress > 0.0:
		draw_arc(center, radius, start_angle, start_angle + TAU * progress, 32, Color.WHITE, 5.0)
