extends Node3D


@onready var interactive_component: InteractiveComponent = $interactive_component
@onready var interactable_component: InteractableComponent = $interactable_component


func _ready() -> void:
	interactive_component.interactable_component_detected.connect(_on_interactable_detected)
	interactable_component.interacted.connect(_on_interactable_interacted)

func _on_interactable_interacted() -> void:
	print("interaction detected")

func _on_interactable_detected(interactable_component: InteractableComponent) -> void:
	interactable_component.interact()
