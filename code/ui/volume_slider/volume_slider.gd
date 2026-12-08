extends HSlider

## Name of the audio bus this slider controls (Master, SFX, Music, ...).
@export var bus_name: String = "Master"

var _bus_index: int = -1


func _ready() -> void:
	_bus_index = AudioServer.get_bus_index(bus_name)
	assert(_bus_index >= 0, "Unknown audio bus: %s" % bus_name)
	value = db_to_linear(AudioServer.get_bus_volume_db(_bus_index))
	value_changed.connect(_on_value_changed)


func _on_value_changed(new_value: float) -> void:
	AudioServer.set_bus_volume_db(_bus_index, linear_to_db(new_value))
