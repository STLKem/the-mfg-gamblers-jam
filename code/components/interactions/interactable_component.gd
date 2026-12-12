extends Area3D

# possibly not the best way to do this

## Is paired with InteractiveComponent
class_name InteractableComponent

## Is emmitted when an interaction with InteractableComponent emitted.
signal interacted

## This function must be called to emit interaction with InteractableComponent
func interact() -> void:
	self.interacted.emit()
