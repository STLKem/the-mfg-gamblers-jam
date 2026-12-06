This is outdated so currently don't reference this (I am updating - des)

# Directories

- `assets`
- `resources`
- `shaders`
- `code`
  - `entities`
  - `ui`
  - `components`
  - `abstract`
  - `globals`

# Description

## assets

Every visual and audio asset of the game.

## resources

Custom resources, including the scripts that define them.
Each resource type must have its own directory.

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

## scripts

Contains every `.gd` file, except the ones that define resources (those live in `resources`).

### code/components

Components are reusable objects in an editor we can easily add to a node and use signals to interact with it.
For every component that will be create there must be a subdirectory for it that will contain the .gd and .tscn files of the component.

### code/entities

Interactive objects in scenes.
Think of `Player`, `Item` etc.
Every new entity must have a new directory for it. For example `Player` will have a player directory.

### code/ui

Contains every ui scene and element.
Each scene/element must have its own directory.

### code/abstract

Base classes that other scripts extend. They are not attached to a scene directly.
Example:

`Entity.gd`:
```gdscript
extends CharacterBody3D
class_name Entity

func move(direction: Vector3) -> void:
	pass
```

### code/globals

Autoload scripts (singletons) that must exist across every scene.
Examples are `global_constants.gd` and `global_events.gd`.

