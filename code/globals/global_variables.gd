extends Node

#TODO possibly change this later to be more variable, used in game tree
const markdown_key: Array[Array] = [[1, -1, -1, -1],[-1, -1, -1, -1],[-1, -1, -1, -1],[-1, -1, -1, -1]]
enum TimePeriod {
	SIXTY_S,
	FUTURE,
}

## Current world era. Change this to switch 60s / Future pools (orders, shelves, etc.).
var current_time_period: TimePeriod = TimePeriod.SIXTY_S

const player_group: String = "player"
const COFFEE_BUTTONS_GROUP: String = "coffee_machine_buttons"

const MAX_NPCS_IN_WORLD: int = 4
