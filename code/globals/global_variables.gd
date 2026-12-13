extends Node

#TODO possibly change this later to be more variable, used in game tree
const MARKDOWN_KEY: Array[Array] = [[1, -1, -1, -1],[-1, -1, -1, -1],[-1, -1, -1, -1],[-1, -1, -1, -1]]

const NPC_NAMES_SIXTY_S: Array[String] = ["Georgia", "Virgil", "Liza", "Vivienne"]
const NPC_NAMES_FUTURE: Array[String] = ["Gemma & Nile", "Lady Diva Sabrina", "Gromuthar", "Phillipe"]

const NPC_FEATURES_SIXTY_S: Array[String] = ["They recently have come into a lot of money", "They work two jobs", "They participate in a local sports group", "They are single"]
const NPC_FEATURES_FUTURE: Array[String] = ["They have one younger brother ", "They currently own a pet", "They have a hidden tattoo", "They have lived “abroad”"]

enum TimePeriod {
	SIXTY_S,
	FUTURE,
}

# TODO this shouldn't be here, the scene must do everything that defines the time period
## Current world era. Change this to switch 60s / Future pools (orders, shelves, etc.).
var CURRENT_TIME_PERIOD: TimePeriod = TimePeriod.SIXTY_S

const PLAYER_GROUP: String = "player"
const COFFEE_BUTTONS_GROUP: String = "coffee_machine_buttons"

# use wisely as using too big number can lead to a crash (possibly this big number is 5)
## maximum npcs that can be in queue at a world
const MAX_NPC_AT_QUEUE: int = 4
