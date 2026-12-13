extends VBoxContainer


func _ready() -> void:
	refresh_settings()
	for child in get_children():
		if child is SliderComponent:
			child.value_change.connect(_on_value_changed)

func refresh_settings() -> void:
	for child in get_children():
		if child is SliderComponent:
			child.value = SettingsManager.get_audio_volume_percent(child.setting_key)
			child.update()

func _on_value_changed(value: float, bus_name: StringName) -> void:
	SettingsManager.set_audio_volume_percent(bus_name, value)
