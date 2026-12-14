class_name NPCResource
extends Resource

enum OrderSpeechStyle {
	NATURAL,
	DRAMATIC,
	PRECISE,
	HESITANT,
	FLIRTY,
}

@export var display_name: String = ""
@export var dialogue_resource: DialogueResource
@export var sprite: Texture2D
## Uniform scale applied to the NPC Sprite3D (sprites are often oversized).
@export var sprite_scale: float = 1.0
@export var patience_seconds: float = 45.0
@export var time_period: GlobalConstants.TimePeriod
@export var order_speech_style: OrderSpeechStyle = OrderSpeechStyle.NATURAL

static var _visited_branches: Dictionary[String, bool] = {}
static var _exhausted_branches: Dictionary[String, bool] = {}


func _branch_key(branch_id: String) -> String:
	var prefix := resource_path if not resource_path.is_empty() else display_name
	return "%s::%s" % [prefix, branch_id]


func is_dialogue_visited(branch_id: String) -> bool:
	return _visited_branches.has(_branch_key(branch_id))


func mark_dialogue_visited(branch_id: String) -> void:
	_visited_branches[_branch_key(branch_id)] = true


func is_dialogue_exhausted(branch_id: String) -> bool:
	return _exhausted_branches.has(_branch_key(branch_id))


func mark_dialogue_exhausted(branch_id: String) -> void:
	_exhausted_branches[_branch_key(branch_id)] = true


static func clear_all_dialogue_history() -> void:
	_visited_branches.clear()
	_exhausted_branches.clear()
