class_name NPCResource
extends Resource

enum TimePeriod {
	SIXTY_S,
	FUTURE,
}

@export var display_name: String = ""
@export var dialogue_resource: DialogueResource
@export var time_period: TimePeriod = TimePeriod.SIXTY_S
@export var sprite: Texture2D
@export var patience_seconds: float = 45.0
