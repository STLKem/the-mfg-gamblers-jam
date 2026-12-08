extends Node

## notifies which clue has been found
signal clue_found(clue: Clue)

## starts the dialogue with that resource.
## Currently the dialogue_callee has no type, it is to be decided in future.
signal start_dialogue(dialogue_resource: DialogueResource, dialogue_callee)
