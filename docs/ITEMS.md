# How to add items

- Create a new scene that inherits `Item` or `PickableItem` (pickable = can be dragged with LMB).
- Add a model and a collider (used for physics and mouse ray grab).
- Choose an `id` (`StringName`). For cups/toppings this feeds recipe matching.
- Examples:
  - `code/entities/items/pickable_items/coffee_test.tscn` — `CoffeeCup` (brewable cup)
  - `code/entities/items/pickable_items/shelf_topping.tscn` — `ShelfTopping` (snaps back to shelf after attach)
  - `code/entities/items/pickable_items/topping_test.tscn` — old scratch placeholder

## Recipes

Format: `temp-base` or `temp-base-topping`  
Examples: `hot-espresso`, `room-latte-caramel`  
Temps: `cold`, `room`, `hot`

## Drag / drop (barista camera)

- LMB hold on a `PickableItem` to drag; release to drop.
- Machine buttons / interactables: short LMB click (ray hits `InteractableComponent`).
- Cup ↔ FRONT ServeSpot: automatic on camera angle switch (A / D or screen edges). No dragging across views.
