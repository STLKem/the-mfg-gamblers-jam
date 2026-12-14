extends Node

signal control_settings_changed(
	mouse_sensitivity_multiplier: float,
	joypad_sensitivity_multiplier: float,
	invert_y: bool
)
signal settings_reset

const SETTINGS_PATH := "user://settings.cfg"
const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
	Vector2i(3840, 2160),
]

var _config := ConfigFile.new()


func _ready() -> void:
	var error := _config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not load settings file: %s (error %d)" % [SETTINGS_PATH, error])
		_config.clear()
	_apply_all_settings()


func get_audio_volume_percent(bus_name: StringName) -> float:
	var default_percent := 100.0
	if bus_name == &"Music" or bus_name == &"SFX":
		default_percent = 40.0
	return clampf(float(_config.get_value("audio", str(bus_name), default_percent)), 0.0, 100.0)


func set_audio_volume_percent(bus_name: StringName, percent: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		push_error("Unknown audio bus: %s" % bus_name)
		return

	var value := clampf(percent, 0.0, 100.0)
	_config.set_value("audio", str(bus_name), value)
	AudioServer.set_bus_volume_linear(bus_index, value / 100.0)
	_save_settings()


func is_fullscreen_enabled() -> bool:
	return bool(_config.get_value("graphics", "fullscreen", false))


func set_fullscreen_enabled(enabled: bool) -> void:
	_config.set_value("graphics", "fullscreen", enabled)
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		_apply_windowed_resolution()
	_save_settings()


func is_vsync_enabled() -> bool:
	return bool(_config.get_value("graphics", "vsync", true))


func set_vsync_enabled(enabled: bool) -> void:
	_config.set_value("graphics", "vsync", enabled)
	_apply_vsync()
	_save_settings()


func get_max_fps() -> int:
	return clampi(int(_config.get_value("graphics", "max_fps", 60)), 0, 360)


func set_max_fps(value: int) -> void:
	var fps := clampi(value, 0, 360)
	_config.set_value("graphics", "max_fps", fps)
	Engine.max_fps = fps
	_save_settings()


func get_resolution_index() -> int:
	return clampi(int(_config.get_value("graphics", "resolution_index", 2)), 0, RESOLUTIONS.size() - 1)


func set_resolution_index(index: int) -> void:
	if index < 0 or index >= RESOLUTIONS.size():
		push_error("Invalid resolution index: %d" % index)
		return

	_config.set_value("graphics", "resolution_index", index)
	if not is_fullscreen_enabled():
		_apply_windowed_resolution()
	_save_settings()


func get_mouse_sensitivity_percent() -> float:
	return clampf(float(_config.get_value("controls", "mouse_sensitivity", 100.0)), 50.0, 200.0)


func set_mouse_sensitivity_percent(value: float) -> void:
	_config.set_value("controls", "mouse_sensitivity", clampf(value, 50.0, 200.0))
	_save_settings()
	_emit_control_settings_changed()


func get_joypad_sensitivity_percent() -> float:
	return clampf(float(_config.get_value("controls", "joypad_sensitivity", 100.0)), 50.0, 200.0)


func set_joypad_sensitivity_percent(value: float) -> void:
	_config.set_value("controls", "joypad_sensitivity", clampf(value, 50.0, 200.0))
	_save_settings()
	_emit_control_settings_changed()


func is_invert_y_enabled() -> bool:
	return bool(_config.get_value("accessibility", "invert_y", false))


func set_invert_y_enabled(enabled: bool) -> void:
	_config.set_value("accessibility", "invert_y", enabled)
	_save_settings()
	_emit_control_settings_changed()


func reset_to_defaults() -> void:
	_config.clear()
	_apply_all_settings()
	_save_settings()
	_emit_control_settings_changed()
	settings_reset.emit()


func _apply_all_settings() -> void:
	for bus_name: StringName in [&"Master", &"Music", &"SFX"]:
		var bus_index := AudioServer.get_bus_index(bus_name)
		if bus_index < 0:
			push_error("Unknown audio bus in default layout: %s" % bus_name)
			continue
		AudioServer.set_bus_volume_linear(bus_index, get_audio_volume_percent(bus_name) / 100.0)

	_apply_vsync()
	Engine.max_fps = get_max_fps()
	if not OS.has_feature("web"):
		if is_fullscreen_enabled():
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			_apply_windowed_resolution()


func _apply_vsync() -> void:
	var mode := DisplayServer.VSYNC_ENABLED if is_vsync_enabled() else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(mode)


func _apply_windowed_resolution() -> void:
	if OS.has_feature("web"):
		return
	var screen := DisplayServer.window_get_current_screen()
	var usable_rect := DisplayServer.screen_get_usable_rect(screen)
	if usable_rect.size.x <= 0 or usable_rect.size.y <= 0:
		push_warning("Cannot position the game window: the current screen has no usable area.")
		return

	var current_size := DisplayServer.window_get_size()
	var decorated_size := DisplayServer.window_get_size_with_decorations()
	var client_position := DisplayServer.window_get_position()
	var decorated_position := DisplayServer.window_get_position_with_decorations()
	var decoration_origin := client_position - decorated_position
	var decoration_size := Vector2i(
		maxi(0, decorated_size.x - current_size.x),
		maxi(0, decorated_size.y - current_size.y)
	)
	var requested_size := RESOLUTIONS[get_resolution_index()]
	var outer_size := requested_size + decoration_size
	var outer_position := usable_rect.position + Vector2i(
		maxi(0, floori(float(usable_rect.size.x - outer_size.x) / 2.0)),
		maxi(0, floori(float(usable_rect.size.y - outer_size.y) / 2.0))
	)

	DisplayServer.window_set_size(requested_size)
	DisplayServer.window_set_position(outer_position + decoration_origin)


func _emit_control_settings_changed() -> void:
	control_settings_changed.emit(
		get_mouse_sensitivity_percent() / 100.0,
		get_joypad_sensitivity_percent() / 100.0,
		is_invert_y_enabled()
	)


func _save_settings() -> void:
	var error := _config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Could not save settings file: %s (error %d)" % [SETTINGS_PATH, error])
