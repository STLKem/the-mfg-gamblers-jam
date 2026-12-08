# Directories

- `assets`
  - `audio`
    - `music`
    - `sfx`
- `resources`
  - `audio_bus_layouts`
- `shaders`
- `scenes`
  - `game_tree`
  - `audio_manager`
  - `entities`
  - `ui`
  - `components`
  - `worlds`
- `scripts`
  - `game_tree`
  - `entities`
  - `ui`
  - `components`
  - `abstract`
  - `globals`
- `test_wyderyn` (scratch/test only; not shipping layout)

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

Don't forget that changing a resource at runtime changes it for every script that uses it, because the resource is shared. Use `duplicate()` or enable "Local to Scene" if you need a unique copy.

## shaders

Contains every shader file of the project.

## scenes

Contains every `.tscn` file.
This directory has subdirectories that mirror some of the `scripts` directories: `ui`, `entities` and `components` (this list must be updated when more directories are added).
A `scripts` directory is mirrored when its objects need a script attached to them.
If a child node of an object (`.tscn`) needs its own script, it is better to make that node a separate `.tscn` inside `components`.

Each feature lives in its own folder:
- `scenes/game_tree/game_tree.tscn`
- `scenes/audio_manager/audio_manager.tscn`
- `scenes/ui/volume_slider/volume_slider.tscn`

### scenes/game_tree

Entry-point scene. Pairs with `scripts/game_tree/game_tree.gd`.

### scenes/audio_manager

Autoload scene for `AudioManager`. Script lives in `scripts/globals/audio_manager/audio_manager.gd`.

### scenes/components

Mirrors `scripts/components`.
Contains reusable objects of the project.
These can be objects like HitboxComponent, HurtboxComponent, PickableComponent etc., as well as PoolingManagerComponent etc.

### scenes/entities

Mirrors `scripts/entities`.
The scenes in this directory are the main interactive objects in the game.
These can be Player, Enemy, Door, Sword etc.
Every entity gets its own subdirectory, e.g. `scenes/entities/player/player.tscn`.

### scenes/ui

Mirrors `scripts/ui`.
Every UI element/scene gets its own subdirectory, e.g. `scenes/ui/volume_slider/volume_slider.tscn`.

### scenes/worlds

Contains in-game scenes that hold a collection of other scenes.
These can be levels, house rooms etc.

## scripts

Contains every `.gd` file, except the ones that define resources (those live in `resources`).
Subdirectories `entities`, `ui` and `components` are mirrored by the directories of the same name in `scenes`.

### scripts/game_tree

Script for the entry-point `GameTree` scene.

### scripts/components

Mirrored by `scenes/components`.
Scripts of the reusable objects.

### scripts/entities

Mirrored by `scenes/entities`.
Scripts of the main interactive objects.

### scripts/ui

Mirrored by `scenes/ui`.
Scripts of menus, HUD etc.

### scripts/abstract

Base classes that other scripts extend. They are not attached to a scene directly.
Example:

`entity.gd`:
```gdscript
extends CharacterBody3D
class_name Entity

func move(direction: Vector3) -> void:
	pass
```

### scripts/globals

Autoload scripts (singletons) that must exist across every scene.
Examples are `global_constants.gd`, `global_signals.gd`, and `audio_manager/audio_manager.gd`.
If the autoload is a scene (nodes + script), keep the `.gd` here and the `.tscn` under `scenes/` (see `scenes/audio_manager/audio_manager.tscn`).
Do not put `.tscn` files inside `scripts/`.

## test_wyderyn

Local scratch/test content only. Do not duplicate shipping scenes here just to copy them — open `scenes/...` instead.
