extends VBoxContainer


func _ready() -> void:
	refresh_settings()
	for child in get_children():
		if child is SliderComponent:
			child.value_change.connect(_on_value_changed)


func refresh_settings() -> void:
	for child in get_children():
		if child is SliderComponent:
			match child.setting_key:
				&"mouse_sensitivity":
					child.value = SettingsManager.get_mouse_sensitivity_percent()
				&"joypad_sensitivity":
					child.value = SettingsManager.get_joypad_sensitivity_percent()
			child.update()


func _on_value_changed(value: float, setting_key: StringName) -> void:
	match setting_key:
		&"mouse_sensitivity":
			SettingsManager.set_mouse_sensitivity_percent(value)
		&"joypad_sensitivity":
			SettingsManager.set_joypad_sensitivity_percent(value)
		_:
			push_error("Unsupported gameplay setting: %s" % setting_key)
