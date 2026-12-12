extends Node

#TODO possibly change this later to be more variable, used in game tree
const markdown_key: Array[Array] = [[1, -1, -1, -1],[-1, -1, -1, -1],[-1, -1, -1, -1],[-1, -1, -1, -1]]

const npc_names_sixty_s: Array[String] = ["One", "Two", "Three", "Four"]
const npc_names_future: Array[String] = ["Five", "Six", "Seven", "Eight"]

const npc_features_sixty_s: Array[String] = ["They recently have come into a lot of money", "They work two jobs", "They participate in a local sports group", "They are single"]
const npc_features_future: Array[String] = ["They have one younger brother ", "They currently own a pet", "They have a hidden tattoo", "They have lived “abroad”"]

enum TimePeriod {
	SIXTY_S,
	FUTURE,
}

## Current world era. Change this to switch 60s / Future pools (orders, shelves, etc.).
var current_time_period: TimePeriod = TimePeriod.SIXTY_S

const player_group: String = "player"
const COFFEE_BUTTONS_GROUP: String = "coffee_machine_buttons"

var current_npc_count: int = 4
