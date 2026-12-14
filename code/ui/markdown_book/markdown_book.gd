extends Control

class_name MarkDownBook

signal selction_confirmed

const SLIDE_IN_DURATION: float = 0.35
const SLIDE_OUT_DURATION: float = 0.28

var panel_array: Array[HBoxContainer] = []

var _names_icons: Dictionary[String, Texture2D] = {
	"Georgia": load("res://assets/2D/characters/gpt.png"),
	"Virgil": load("res://assets/2D/characters/virgil.png"),
	"Liza": load("res://assets/2D/characters/liza.png"),
	"Vivienne": load("res://assets/2D/characters/vivienne.png"),
	"Gemma & Nile": load("res://assets/2D/characters/gemma_nile.png"),
	"Lady Diva Sabrina": load("res://assets/2D/characters/diva_sabrina.png"),
	"Gromuthar": load("res://assets/2D/characters/gromuthar.png"),
	"Philippe": load("res://assets/2D/characters/philippe.png"),
	"Phillipe": load("res://assets/2D/characters/philippe.png")
}

@export var current_day: int = 1:
	set(value):
		for panel in self.panel_array:
			panel.set_day(value)
		current_day = value

@onready var panel_container: VBoxContainer = $VBoxContainer/PanelContainer
@onready var npc_image: TextureRect = $"npc image"
@onready var confirm_button: TextureButton = $VBoxContainer/ConfirmButton

var _current_panel: MarkdownPanel
var _slide_tween: Tween
var _is_closing: bool = false

func _ready() -> void:
	GlobalSignals.update_markdown_book.connect(update_markdown_book)
	npc_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	npc_image.visible = false
	for node in self.panel_container.get_children():
		if not node is MarkdownPanel:
			continue
		var panel: MarkdownPanel = node
		panel.mouse_entered_panel.connect(_on_mouse_entered_panel)
		panel.mouse_exited_panel.connect(_on_mouse_exited_panel)
		panel.set_day(self.current_day)
		self.panel_array.append(panel)

func open_book() -> void:
	if _slide_tween != null:
		_slide_tween.kill()
		_slide_tween = null
	_is_closing = false
	confirm_button.disabled = false
	_unset_texture()
	var viewport_height := get_viewport_rect().size.y
	if viewport_height <= 0.0:
		viewport_height = 1080.0
	position.y = viewport_height
	visible = true
	_slide_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(self, "position:y", 0.0, SLIDE_IN_DURATION)

func close_book() -> void:
	if not visible or _is_closing:
		return
	if _slide_tween != null:
		_slide_tween.kill()
		_slide_tween = null
	_is_closing = true
	confirm_button.disabled = true
	_unset_texture()
	var viewport_height := get_viewport_rect().size.y
	if viewport_height <= 0.0:
		viewport_height = 1080.0
	_slide_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_slide_tween.tween_property(self, "position:y", viewport_height, SLIDE_OUT_DURATION)
	await _slide_tween.finished
	_slide_tween = null
	_is_closing = false
	confirm_button.disabled = false
	visible = false
	position.y = 0.0

func hide_immediate() -> void:
	if _slide_tween != null:
		_slide_tween.kill()
		_slide_tween = null
	_is_closing = false
	confirm_button.disabled = false
	_unset_texture()
	visible = false
	position.y = 0.0

## sets the given value > 0 as current day for each panel
func set_day(value: int) -> void:
	if value > 0:
		self.current_day = value

## sets given array of size 4 as labels for each panel.
## index 0 is the top panel
func set_labels(values: Array[String], time_period: GlobalConstants.TimePeriod) -> void:
	if len(values) != len(self.panel_array):
		return
	
	for i in range(len(self.panel_array)):
		self.panel_array.get(i).set_label(values.get(i), time_period)
		self.panel_array.get(i).upd_clue(time_period)

## sets given array of size 4 as labels for every panel's button rows
func set_button_labels(values: Array[String]) -> void:
	for panel in self.panel_array:
		panel.set_button_labels(values)

## resets all states for each button on each label to be unselected
func reset_states() -> void:
	for panel in self.panel_array:
		panel.reset_states()

func is_completed() -> bool:
	return false

## compares the given key to the answers that are currently selected.
## index 0 is the top panel
func compare_to_key(key: Array[Array]) -> bool:
	if len(key) != len(self.panel_array):
		return false
	
	for i in range(len(self.panel_array)):
		if not self.panel_array.get(i).compare_to_key(key.get(i)):
			return false
	return true

# shit idea, must have made it as export variable for time_period to set it in editor
func update_markdown_book(time_period: GlobalConstants.TimePeriod) -> void:
	var names: Array[String] = GlobalConstants.NPC_NAMES_SIXTY_S if time_period == GlobalConstants.TimePeriod.SIXTY_S else GlobalConstants.NPC_NAMES_FUTURE
	var lables: Array[String] = GlobalConstants.NPC_FEATURES_SIXTY_S if time_period == GlobalConstants.TimePeriod.SIXTY_S else GlobalConstants.NPC_FEATURES_FUTURE 
	set_labels(names, time_period)
	set_button_labels(lables)

func _on_mouse_entered_panel(panel: MarkdownPanel) -> void:
	if _is_closing:
		return
	_set_texture_on_panel(panel)

func _on_mouse_exited_panel(panel: MarkdownPanel) -> void:
	if _current_panel == panel:
		_unset_texture()

func _set_texture_on_panel(panel: MarkdownPanel) -> void:
	_current_panel = panel
	var tex: Texture2D = _names_icons.get(panel.current_name)
	npc_image.texture = tex
	npc_image.visible = tex != null
	if tex == null:
		return
	var panel_rect := panel.get_global_rect()
	var img_size := npc_image.size
	var viewport_size := get_viewport_rect().size
	var target_x := panel_rect.position.x - img_size.x - 24.0
	var target_y := panel_rect.position.y + (panel_rect.size.y - img_size.y) * 0.5
	target_x = clampf(target_x, 16.0, maxf(16.0, viewport_size.x - img_size.x - 16.0))
	target_y = clampf(target_y, 16.0, maxf(16.0, viewport_size.y - img_size.y - 16.0))
	npc_image.global_position = Vector2(target_x, target_y)

func _unset_texture() -> void:
	npc_image.texture = null
	npc_image.visible = false
	_current_panel = null

func _on_confirm_button_pressed() -> void:
	if _is_closing:
		return
	self.selction_confirmed.emit()
