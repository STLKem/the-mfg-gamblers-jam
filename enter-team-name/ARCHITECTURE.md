# Architecture

This document describes how the project is structured: the main classes, how they interact, and how to extend them.

# Overview

## Core principles

- **Composition over inheritance.** Behavior is built by combining small reusable components instead of deep class hierarchies.
- **Signals up, calls down.** A parent may call methods on its children. A child never reaches up to its parent; it emits a signal instead.

# Main classes

| Class | Type | Responsibility |
|-------|------|----------------|
| `GameTree` | Scene | Entry point. Loads levels, updates UI. |


# Class relationships


```mermaid
graph TD
	GameTree --> World
	GameTree --> UI
	World --> Entity
	World --> Component
	Entity --> Component
```

`World` means what is currently loaded from `scenes/worlds`.
`Entity` means an interactive object from `scenes/entities`.
`Component` means 

# Autoloads

Global singletons registered in **Project Settings → Globals → Autoload**. They live in `scripts/globals`.

| Name | Responsibility |
|------|----------------|
| `global_constants` | Constants that every object can use in the game. |
| `global_signals` | Global signals. |

# Components

A component is a small scene with a script that adds **one** piece of behavior to its parent (for example health, hitbox, or pickup logic).
The parent owns its components and wires them together.

## Creating a new component

1. Create the script in `scripts/components/`, for example `health_component.gd`.
2. Give it a `class_name` ending with `Component`.
3. Create a scene in `scenes/components/` with the script attached to the root node.
4. Expose settings with `@export` and events with `signal`.
5. Make sure it works alone and does not assume anything about its parent.

```gdscript
class_name HealthComponent
extends Node

signal health_changed(new_health: int)
signal died

@export var max_health: int = 100

var health: int

func _ready() -> void:
	health = max_health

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

# Conventions

| Thing | Style | Example |
|-------|-------|---------|
| Files and folders | `snake_case` | `health_component.gd` |
| class_names (`class_name`) | `PascalCase` | `HealthComponent` |
| classes (`class`) | `PascalCase` | `StateMachine` |
| Nodes in scenes | `PascalCase` | `HurtboxComponent` |
| Variables and functions | `snake_case` | `take_damage` |
| Signals | past tense `snake_case` | `health_changed`, `died` |
| Constants | `UPPER_SNAKE_CASE` | `MAX_SPEED` |
| Private members | leading underscore | `_velocity` |
