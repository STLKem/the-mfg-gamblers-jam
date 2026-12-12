extends Node


## notifies which clue has been found
@warning_ignore("unused_signal")
signal clue_found(clue: Clue)

## starts the dialogue with that resource.
## Currently the dialogue_callee has no type, it is to be decided in future.
@warning_ignore("unused_signal")
signal start_dialogue(dialogue_resource: DialogueResource, dialogue_callee)

## npc placed an order
@warning_ignore("unused_signal")
signal order_placed(recipe: String)

## coffee was given to the npc (true = correct)
@warning_ignore("unused_signal")
signal order_resolved(success: bool)

## patience ran out
@warning_ignore("unused_signal")
signal order_timed_out

## patience bar value from 1 to 0
@warning_ignore("unused_signal")
signal patience_updated(ratio: float)

## cup was served / consumed and should respawn empty
@warning_ignore("unused_signal")
signal cup_consumed

## initiates the day to restart
@warning_ignore("unused_signal")
signal timeloop_initiated

## shows markdown book
@warning_ignore("unused_signal")
signal show_markdown_book

## updates markdown book with names and options
@warning_ignore("unused_signal")
signal update_markdown_book

## called when all the npcs are served in the current world
@warning_ignore("unused_signal")
signal all_npcs_served
