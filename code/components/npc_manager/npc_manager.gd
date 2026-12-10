extends Node3D

class_name NPCManager

#@export var npc_resources

@export var _npc_spawn: Marker3D

var npc_packed_scene: PackedScene = preload("res://code/entities/npc/npc.tscn")
var _current_npc: NPC

func _ready() -> void:
	pass

func get_npc() -> NPC:
	return _current_npc

func spawn_npc(npc_resource: NPCResource) -> void:
	var npc: NPC = npc_packed_scene.instantiate()
	npc.dialogue_resource = npc_resource.dialogue_resource
	npc.patience_seconds = npc_resource.patience_seconds
	
	_add_npc(npc)

func _add_npc(npc: NPC) -> void:
	if _current_npc != null:
		_current_npc.queue_free()
	
	_current_npc = npc 
	add_child(_current_npc)
	_current_npc.global_position = _npc_spawn.global_position
