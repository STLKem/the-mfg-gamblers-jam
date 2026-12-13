extends VBoxContainer

@onready var invert_y_check: CheckButtonComponent = $InvertY


func _ready() -> void:
	refresh_settings()
	invert_y_check.value_change.connect(_on_value_changed)


func refresh_settings() -> void:
	invert_y_check.value = SettingsManager.is_invert_y_enabled()
	invert_y_check.update()


func _on_value_changed(value: bool, setting_key: StringName) -> void:
	if setting_key != &"invert_y":
		push_error("Unsupported accessibility setting: %s" % setting_key)
		return
	SettingsManager.set_invert_y_enabled(value)
