extends Node3D

func _ready() -> void:
	#_start_dialogue(preload("res://resources/dialogue_resources/test_dialogue_resource.dialogue"))
	pass

func _start_dialogue(dialogue_resource: DialogueResource) -> void:
	DialogueManager.show_dialogue_balloon(dialogue_resource)
