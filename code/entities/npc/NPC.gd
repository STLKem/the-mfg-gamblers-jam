extends CharacterBody3D

## This is a base class of an NPC.
## To create an NPC that will be in a game, you must create a new node that instantiates this
## and add the model and collsiions to it.
class_name NPC

## TODO: change to DialogueResource
@export var dialogue_resource: String
