extends Area3D

## Is paired with InteractableComponent.
class_name InteractiveComponent

## Is emitted when an InteractableComponent was detected within the area of InteractiveComponent.
signal interactable_component_detected(interactable_component: InteractableComponent)

## Is emitted when an InteractableComponent left InteractiveComponent area.
signal interactable_component_undetected(interactable_component: InteractableComponent)

func _ready() -> void:
	self.area_entered.connect(_on_area_entered)
	self.area_exited.connect(_on_area_exited)

func _on_area_entered(area: Area3D) -> void:
	if not area is InteractableComponent: return
	
	self.interactable_component_detected.emit(area)

func _on_area_exited(area: Area3D) -> void:
	if not area is InteractableComponent: return 
	
	self.interactable_component_undetected.emit(area)
