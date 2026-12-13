extends ShelfTopping

class_name TrayTopping

## Legacy shelf-style topping helper. Not used by ToppingTray / DragableTopping.
## Kept for reference / older scenes — do not wire into the tray pull flow.


func _ready() -> void:
	super._ready()
	drag_radius = 0.1
	base_offset = 0.04
