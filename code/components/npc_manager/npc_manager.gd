extends Node3D

class_name NPCManager

#@export var npc_resources

@export var _npc_spawn: Marker3D

var npc_packed_scene: PackedScene = preload("res://code/entities/npc/npc.tscn")
var current_npc: NPC

func _ready() -> void:
	pass

func spawn_npc(npc_resource: NPCResource) -> void:
	var npc: NPC = npc_packed_scene.instantiate()
	npc.dialogue_resource = npc_resource.dialogue_resource
	npc.patience_seconds = npc_resource.patience_seconds
	
	_add_npc(npc)

func _add_npc(npc: NPC) -> void:
	if current_npc != null:
		current_npc.queue_free()
	
	current_npc = npc 
	add_child(current_npc)
	current_npc.global_position = _npc_spawn.global_position
