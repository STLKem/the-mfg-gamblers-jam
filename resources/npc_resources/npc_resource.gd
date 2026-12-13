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
