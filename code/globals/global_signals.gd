extends Node

## notifies which clue has been found
signal clue_found(clue: Clue)

## starts the dialogue with that resource.
## Currently the dialogue_callee has no type, it is to be decided in future.
signal start_dialogue(dialogue_resource: DialogueResource, dialogue_callee)

## npc placed an order
signal order_placed(recipe: String)

## coffee was given to the npc (true = correct)
signal order_resolved(success: bool)

## patience ran out
signal order_timed_out

## patience bar value from 1 to 0
signal patience_updated(ratio: float)

## spawn the next npc
signal request_next_npc

## cup was served / consumed and should respawn empty
signal cup_consumed

## timeloops back in time (restarts level or smth)
signal timeloop_initiated
