# Directories

- `assets`
  - `audio`
	- `music`
	- `sfx`
- `resources`
  - `audio_bus_layouts`
  - `dialogue_resources`
- `shaders`
- `code`
  - `entities`
    - `player`
    - `camera_movement`
    - `customer_npc`
    - `order_board`
    - `coffee_machine`
    - `items`
      - `pickable_items`
      - `coffee_logic`
    - `topping_shelf`
  - `ui`
    - `dialogue_baloon`
    - `main_menu`
    - `main_menu_button`
    - `quota_ui`
    - `screen_fade`
    - `volume_slider`
    - `patience_meter`
    - `temp_coffee_craft`
  - `components`
    - `interactions`
  - `abstract`
  - `globals`
    - `audio_manager`
  - `game_tree`
  - `worlds`
	- `des-test`
	- `test_wyderyn`
	- `shynor`

# Description

## assets

Every visual and audio asset of the game.
Audio files live under `assets/audio/music` and `assets/audio/sfx` (snake_case filenames).
Do not put scripts or scenes here.

## resources

Custom resources, including the scripts that define them.
Each resource type must have its own directory.
Engine resources used by the project (for example `AudioBusLayout`) also live here, e.g. `resources/audio_bus_layouts/`.

Example: the script `item_resource.gd`

```gdscript
extends Resource
class_name ItemResource

@export var item_name: String
@export var durability: int
```

will have a directory `item_resources/` that contains every `.tres` file of that resource.

Don't forget that changing a resource at runtime changes it for every object that uses it, because the resource is shared. Use `duplicate()` or enable "Local to Scene" if you need a unique copy.

## shaders

Contains every shader file of the project.

## code

Contains every file that will be used directly (or indirectly in the game), except the ones that define resources (those live in `resources`).

### code/components

Components are reusable objects in an editor we can easily add to a node and use signals to interact with it.
For every component that will be create there must be a subdirectory for it that will contain the .gd and .tscn files of the component.

### code/entities

Interactive objects in scenes.
Think of `Player`, `CameraMovement`, `Item` etc.
Every new entity must have a new directory for it. For example `Player` will have a `player` directory, and `CameraMovement` lives in `camera_movement/`.

| Entity | Path | Role |
|--------|------|------|
| `Player` | `code/entities/player/` | Legacy FPS controller (plusplus_test machine raycast) |
| `CameraMovement` | `code/entities/camera_movement/` | Barista camera: angles + LMB drag/click |
| `CustomerNPC` | `code/entities/customer_npc/` | Customer order + drop serve |
| `CoffeeRecipe` | `code/entities/items/coffee_logic/` | Data "class" for one drink and its recipe |
| `OrderBoard` | `code/entities/order_board/` | 3D order ticket on the front counter |
| `CoffeeMachine` | `code/entities/coffee_machine/` | Brew UI (temp/base/brew) + CupSlot |
| `ToppingShelf` | `code/entities/topping_shelf/` | Placeholder 3D toppings beside machine |
| `CoffeeCup` | `code/entities/items/` | Single drag cup with brew state |

### code/ui

Contains every ui scene and element.
Each scene/element must have its own directory.

| UI | Path | Role |
|----|------|------|
| `DialogueBalloon` | `code/ui/dialogue_baloon/` | Dialogue Manager balloon |
| `MainMenu` | `code/ui/main_menu/` | Main menu |
| `QuotaUI` | `code/ui/quota_ui/` | Daily coffee quota (not wired into order flow yet) |
| `PatienceMeter` | `code/ui/patience_meter/` | Always-on order patience bar |
| `TempCoffeeCraft` | `code/ui/temp_coffee_craft/` | Legacy HUD brew (unused on shynor; 3D machine replaced it) |
| `ScreenFade` | `code/ui/screen_fade/` | Fade overlay |
| `VolumeSlider` | `code/ui/volume_slider/` | Audio volume control |

### code/abstract

Base classes that other scripts extend. They are not attached to a scene directly.
Example:

`entity.gd`:
```gdscript
extends CharacterBody3D
class_name Entity

func move(direction: Vector3) -> void:
	pass
```

### code/globals

Autoload scripts (singletons) that must exist across every scene.
Script-only autoloads live as flat files here; autoloads that need a scene get their own subdirectory (+ matching `.tscn`).

| Global | Path | Role |
|--------|------|------|
| `GlobalConstants` | `code/globals/global_constants.gd` | Shared constants |
| `GlobalSignals` | `code/globals/global_signals.gd` | Signal bus (clues, dialogue, orders, patience) |
| `CoffeeManager` | `code/globals/coffee_manager.gd` | Current coffee recipe state |
| `OrderManager` | `code/globals/order_manager.gd` | Needed coffee recipe info and funcs |
| `AudioManager` | `code/globals/audio_manager/` | Music/SFX players (scene autoload) |

### code/worlds

Scratch and test levels. Each person/feature gets a subdirectory under `code/worlds/<name>/`.

| World | Path | Role |
|-------|------|------|
| `des-test` | `code/worlds/des-test/` | Dialogue / des scratch |
| `test_wyderyn` | `code/worlds/test_wyderyn/` | Audio settings scratch |
| `shynor` | `code/worlds/shynor/` | Full barista loop: machine, toppings, ServeSpot, NPC orders |
| `plusplus_test` | `code/worlds/plusplus_test/` | FPS player + coffee machine button raycast scratch |
