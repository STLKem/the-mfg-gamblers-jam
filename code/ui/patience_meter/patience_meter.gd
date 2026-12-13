extends CanvasLayer

# guess ill try to stick to whoevers coding style this is -- larp god worm 2027


@onready var _root: Control = $Root
@onready var _bar: ProgressBar = $Root/PatienceBar
@onready var _time_left: Label = $Root/TimeLeft
@onready var _clock: TextureRect = $Root/Clock

var clock_anim_tick: float = 0

var clock_tween: Tween
var bar_tween: Tween

var last_visibility: bool = false

var _in_dialogue: bool = false


func _ready() -> void:
	_bar.min_value = 0.0
	_bar.max_value = 1.0
	_bar.value = 0.0
	_time_left.text = ""
	_root.visible = false
	GlobalSignals.patience_updated.connect(_on_patience_updated)
	GlobalSignals.order_placed.connect(_on_order_placed)
	GlobalSignals.order_resolved.connect(_on_order_resolved)
	GlobalSignals.order_timed_out.connect(_on_order_timed_out)
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _on_patience_updated(ratio: float, patience_remaining: float, delta: float) -> void:
	_bar.value = clampf(ratio, 0.0, 1.0)
	
	# clock animation. it speeds up based on how much time u have left
	clock_anim_tick += (2 + (1 - ratio) * 8) * delta
	
	_clock.rotation_degrees = sin(clock_anim_tick / 2) * 4
	
	_clock.scale.x = 1 + sin(clock_anim_tick) * 0.1
	_clock.scale.y = 1 + sin(clock_anim_tick) * 0.1
	
	# i might actually be dumb but it works
	var clock_region_thing = (1 - ceil(ratio * 8) / 8) * 64 * 8
	
	# is there a global function to format time already? im just gonna do it here mb mb...
	var mins = int(patience_remaining) / 60.0
	var secs = int(patience_remaining) % 60
	_time_left.text = "%02d:%02d" % [mins, secs]
	
	var clock_texture := _clock.texture as AtlasTexture
	if clock_texture != null:
		clock_texture.region = Rect2(clock_region_thing, 0.0, 64.0, 64.0)
	_clock.queue_redraw()
	_update_visibility()


func _on_order_placed(_recipe: String) -> void:
	_bar.value = 1.0
	clock_anim_tick = 0
	_update_visibility()


func _on_order_resolved(_success: bool) -> void:
	_bar.value = 0.0
	_update_visibility()


func _on_order_timed_out() -> void:
	_bar.value = 0.0
	_update_visibility()


func _on_dialogue_started(_resource: DialogueResource) -> void:
	_in_dialogue = true
	_update_visibility()


func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_in_dialogue = false
	_update_visibility()


func _update_visibility() -> void:
	var has_order := OrderManager.has_active_order()
	var visibility = has_order and _bar.value > 0.0 and not _in_dialogue
	
	if visibility == last_visibility: return
	
	if bar_tween: bar_tween.kill()
	if clock_tween: clock_tween.kill()
	
	if visibility:
		_root.visible = true
		_root.position.y = -40
		
		bar_tween = create_tween()
		bar_tween.tween_property(_root, "position:y", 30, 1.0).set_trans(Tween.TRANS_BACK)
	else:
		bar_tween = create_tween()
		clock_tween = create_tween().set_parallel(true)
		
		var clock_texture := _clock.texture as AtlasTexture
		if clock_texture != null:
			clock_texture.region = Rect2(0.0, 0.0, 64.0, 64.0)
		_clock.queue_redraw()
		
		bar_tween.tween_property(_root, "position:y", -40, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		
		clock_tween.tween_property(_clock, "rotation_degrees", 360, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		clock_tween.tween_property(_clock, "scale", Vector2(1.0, 1.0), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		
		await bar_tween.finished
		if !last_visibility:
			_root.visible = false
	
	last_visibility = visibility
