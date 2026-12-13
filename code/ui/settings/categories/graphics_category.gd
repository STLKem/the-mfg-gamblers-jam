class_name GraphicsCategory
extends VBoxContainer

@onready var fullscreen_check: CheckButtonComponent = $CheckBox
@onready var vsync_check: CheckButtonComponent = $CheckBox2
@onready var max_fps_box: ValueBoxComponent = $ValueBox
@onready var resolution_option: OptionButton = $ResolutionOption

func _ready() -> void:
	for resolution in SettingsManager.RESOLUTIONS:
		resolution_option.add_item("%d x %d" % [resolution.x, resolution.y])
	resolution_option.item_selected.connect(_on_resolution_selected)
	refresh_settings()

func refresh_settings() -> void:
	fullscreen_check.value = SettingsManager.is_fullscreen_enabled()
	fullscreen_check.update()
	vsync_check.value = SettingsManager.is_vsync_enabled()
	vsync_check.update()
	max_fps_box.value = SettingsManager.get_max_fps()
	max_fps_box.update()
	resolution_option.select(SettingsManager.get_resolution_index())
	resolution_option.disabled = SettingsManager.is_fullscreen_enabled()

func _on_resolution_selected(index: int) -> void:
	SettingsManager.set_resolution_index(index)

func _on_check_box_value_change(value: bool, _key: StringName) -> void:
	SettingsManager.set_fullscreen_enabled(value)
	resolution_option.disabled = value

func _on_value_box_value_change(value: int) -> void:
	SettingsManager.set_max_fps(value)

func _on_check_box_2_value_change(value: bool, _key: StringName) -> void:
	SettingsManager.set_vsync_enabled(value)
