# Architecture

This document describes how the project is structured: the main classes, how they interact, and how to extend them.

# Overview

## Core principles

- **Composition over inheritance.** Behavior is built by combining small reusable components instead of deep class hierarchies.
- **Signals up, calls down.** A parent may call methods on its children. A child never reaches up to its parent; it emits a signal instead.

# Main classes

| Class | Type | Responsibility |
|-------|------|----------------|
| `GameTree` | Node | Entry point. Loads levels, updates UI. |
| `CameraMovement` | Node3D | FRONT/MACHINE angles, LMB drag items, LMB click machine buttons, auto cup transfer to ServeSpot. `code/entities/camera_movement/`. |
| `CustomerNPC` | Node3D | Customer orders; serve via NPCManager CupServeZone on cup touch. Recipes use `temp-base[-topping]`. `code/entities/customer_npc/`. |
| `CoffeeRecipe` RefCounted | "Class" that provides standard funcs and defs for coffee recipe. `code/entities/items/coffee_logic/`. |
| `OrderBoard` | Node3D | Front-counter 3D order ticket showing full recipe. `code/entities/order_board/`. |
| `PatienceMeter` | CanvasLayer | Always-on patience HUD.`code/ui/patience_meter/`. |
| `CoffeeMachine` | Node3D | 3D machine: temp button, base select, brew into CupSlot, screen label. `code/entities/coffee_machine/`. |
| `CoffeeCup` / `ShelfTopping` | RigidBody3D | LMB drag cup; toppings snap back to shelf after attach. |

# Class relationships

```mermaid
graph TD
	GameTree --> World
	GameTree --> UI
	World --> Entity
	World --> Component
	Entity --> Component
```

`World` means what is currently loaded from `code/worlds`.
`Entity` means an interactive object from `code/entities`.
`Component` means a reusable behavior scene from `code/components`.

# Autoloads

Global singletons registered in **Project Settings → Globals → Autoload**.
Scripts/scenes live under `code/globals` (for example `code/globals/audio_manager/audio_manager.tscn`).

| Name | Responsibility |
|------|----------------|
| `GlobalConstants` | Constants that every object can use in the game. |
| `GlobalSignals` | Global signals (including order/patience). |
| `AudioManager` | Plays and switches music/SFX via named `AudioStreamPlayer` nodes. |
| `DialogueManager` | Dialogue addon autoload (balloon + dialogue flow). |
| `CoffeeManager` | Currently brewing cup. |
| `OrderManager` | Owns active coffee order, handles recipes and recipe board. |

# Components

A component is a small scene with a script that adds **one** piece of behavior to its parent (for example health, hitbox, or pickup logic).
The parent owns its components and wires them together. Check COMPONENTS.md to see the detailed explanation for each component.

## The list of component we currently have

| Name | Type | Short description |
|------|------|------------------|
| `InteractableComponent` | Area3D | Pair with `InteractiveComponent` to make interactions between objects |
| `InteractiveComponent` | Area3D | Pair with `InteractableComponent` to make interactions between objects |

## Creating a new component

1. Create a subdirectory under `code/components/`, for example `health_component/`.
2. Create the script there, for example `health_component.gd`, with a `class_name` ending with `Component`.
3. Create the matching `.tscn` in that same subdirectory with the script on the root node.
4. Expose settings with `@export` and events with `signal`.
5. Make sure it works alone and does not assume anything about its parent.
6. Add a description for every public function and signal of the component (use godot's `##`).

```gdscript
class_name HealthComponent
extends Node

## reports a change of the helth
signal health_changed(new_health: int)

## is emitted only once, when the health is less or equal to zero
signal died

@export var max_health: int = 100

var health: int

func _ready() -> void:
	health = max_health

## decrements the components health variable by value in the amount
func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	health_changed.emit(health)
	if health == 0:
		died.emit()
```

## Attaching a component

Add the component scene as a child of the entity in the editor:
The entity then gets a reference to it:

```gdscript
@onready var health_component: HealthComponent = $HealthComponent
```

Prefer `@export var health_component: HealthComponent` when the component is not a direct child, so the reference is set in the Inspector.

# Component communication

Choose the simplest option that works.

| Situation | Use |
|-----------|-----|
| Component tells its owner something happened | Signal, connected by the owner |
| Owner tells a component to do something | Direct method call |
| Two sibling components need each other | Owner connects them, or an `@export` reference |
| Unrelated objects need to talk | Signal bus autoload (use sparingly) |

## Example: wiring components in an entity

The entity is the only place that knows about both components. They stay independent of each other.

```gdscript
extends CharacterBody2D

@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox_component: HurtboxComponent = $HurtboxComponent

func _ready() -> void:
	hurtbox_component.hit.connect(health_component.take_damage)
	health_component.died.connect(queue_free)
```

## Things to avoid

- `get_parent()` or `get_node("../..")` inside a component.
- Components that call methods on each other directly.
- Long chains of `get_node()` paths. Use `@export` references or `%UniqueName` nodes.

# Resources

Custom resources hold shared data. See `resources` in `STRUCTURE.md`.

- A resource is shared by every object that loads it. Use `duplicate()` or **Local to Scene** if each object needs its own copy.
- Do not store runtime state in a shared resource.

# How to use balloon

the start_balloon uses dialogue_resource which is DialogueResource and a context about the called, which is a callee,
the callee doesn't have a type, which means we basically guess it may have functions that dialogue can call.
Use GlobalSignals.start_balloon(dialogue_resouce, self).

# Conventions

- Don't connect signals in editor, only in code.
- Don't make groups in editor, they must be created in code and a constant that contains this group name must be created in global_constants.gd.
- When you make a group, the group name MUST have only the objects of the same type and a clear name that explains what objects are there, 
this group name MUST be saved in global_constants in const with the name of the group in one/two words and a _GROUP at the end 
(type must be String) (example const BULLETS_GROUP: String = "bullets".
- No @tool scripts inside scripts that will be used in a game (any script that will be run in a game), also normally if you want to make a @tool script, please explain the reason to me.

| Thing | Style | Example |
|-------|-------|---------|
| files | `snake_case` | `health_component.gd` |
| directories | plural `snake case` | `components` |
| class_names (`class_name`) | `PascalCase` | `HealthComponent` |
| classes (`class`) | `PascalCase` | `StateMachine` |
| nodes in scenes | `PascalCase` | `HurtboxComponent` |
| variables and functions | `snake_case` | `take_damage` |
| signals | past tense `snake_case` | `health_changed`, `died` |
| constants | `UPPER_SNAKE_CASE` | `MAX_SPEED` |
| private members | leading underscore `snake_case` | `_velocity` |
