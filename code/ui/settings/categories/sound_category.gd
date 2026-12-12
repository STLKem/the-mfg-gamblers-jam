extends VBoxContainer

@onready var children = get_children()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	_connect_sound_ui()
	
	
func _connect_sound_ui():
	for i in children:
		if i.has_signal("value_change") and i is SliderComponent:
			i.connect("value_change", _on_value_changed)
		else:
			push_warning("%d is not a slider" % i)
			


func _on_value_changed(value: int, bus: StringName):

	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus),value/100.0)
