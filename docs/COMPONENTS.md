# Components

This file is about the detailed explanation for each of the component and how to use them.

## Interactions with InteractableComponent and InteractiveComponent

Use `InteractiveComponent` to detect a `InteractableComponent`.
When the component is detected, you can use `InteractiveComponent.interact()` to emit interaction.
Example:
```gdscript
### door.gd
# has interactable component added to the tree and saved to interactable_component variable

func _ready() -> void:
	interactable_component.interacted.connect(_on_interacted)

func _on_interacted() -> void:
	print("Interacting with door")

### player.gd
# has InteractiveComponent added to the tree and saved to interactive_component variable

func _ready() -> void:
	interactive_component.interactable_component_detected.connect(_on_interactable_detected)

func _on_interactable_detected(interactable_component: InteractableComponent) -> void:
	interactable_component.interact() # emits interaction
```
