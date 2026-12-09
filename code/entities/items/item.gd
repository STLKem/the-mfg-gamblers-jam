extends RigidBody3D

class_name Item

@export var id: StringName
@export var tags: Array[StringName] = []

## used only to save the gravity scale
var _gravity_scale: float

func _ready() -> void:
	_gravity_scale = gravity_scale

## Whether this item would accept the other one. Default: accepts nothing.
## TODO: make this function
func can_add(_item: Item) -> bool:
	return false

## Tries to attach the item. Returns true if it was accepted.
func add(item: Item) -> bool:
	tags.append_array(item.get_signature())
	return true

## What this item contributes to a comparison (itself + anything it holds).
func get_signature() -> Array[StringName]:
	return [id]

## if to is true, then the item can fall, if false, the item won't fall
func set_physics_enabled(to: bool) -> void:
	if to:
		gravity_scale = _gravity_scale
	else:
		gravity_scale = 0

## True if this item's signature equals the expected list (order-independent).
func matches(expected: Array[StringName]) -> bool:
	var wanted := expected.duplicate()
	wanted.sort()
	var sig := get_signature()
	sig.sort()
	return sig == wanted
