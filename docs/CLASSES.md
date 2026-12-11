# Foreward
If you see other classes that need docs explaining what they do, please put them here so we know what tools we have

# CoffeeRecipe

`code/ref_counted/coffee_logic/coffee_recipe.gd` — describes one drink. It is plain data: no nodes, no signals.

## Constants

| Type | Name | What it is |
|------|------|------------|
| `Array[String]` | `TEMP` | Allowed temperatures: `cold`, `room`, `hot`. |
| `Array[String]` | `BASE` | Allowed bases: `lungo`, `americano`, `doppio`, `espresso`, `macchiato`, `ristretto`. |
| `Array[String]` | `MILK` | Allowed milks. Not used in orders until `MILK_ENABLED` is true. |
| `Array[String]` | `TOPPING` | Allowed toppings: `caramel`, `chocolate`, `vanilla`, `cinnamon`. |
| `bool` | `MILK_ENABLED` | `false` for now. While false, random drinks never include milk. |
| `float` | `PLAIN_CHANCE` | `0.4`. Chance that a random drink skips the topping (and the milk, once enabled). |
| `String` | `SEPERATOR` | `"-"`. The character between the parts of a key. |
| `Dictionary` | `SPOKEN_NAMES` | Nicer words for ids when spoken, e.g. `room` becomes `room temperature`. |

## Functions

| Returns | Function | Arguments | What it does and when to use it |
|---------|----------|-----------|---------------------------------|
| `CoffeeRecipe` | `CoffeeRecipe.new` | `temp = ""`, `base = ""`, `milk = ""`, `topping = ""` | Makes a new drink object from the arguments passed. Use it when you already have the parts separately. Example: `CoffeeRecipe.new("hot", "espresso", "", "vanilla")` |
| `CoffeeRecipe` | `CoffeeRecipe.recipe_from_key` | `key: String` | Makes a CoffeeRecipe object from a key string. Example: `CoffeeRecipe.recipe_from_key("hot-espresso-vanilla")` |
| `CoffeeRecipe` | `CoffeeRecipe.gen_random_recipe` | none | Makes a random drink that is always valid. Use it for customers with no fixed order. Example: `var drink := CoffeeRecipe.gen_random_recipe()` |
| `bool` | `is_valid` | none | True if the drink has a known temperature and base, and any milk or topping is a known one. Check this before trusting a drink built from outside text. Example: `if not recipe.is_valid(): return` |
| `String` | `to_key` | none | Turns the CoffeeRecipe into its key string, `temp-base[-milk][-topping]`. This is the form to send through signals or compare. Returns `""` if temperature or base is missing. Example: `recipe.to_key()` gives `"hot-espresso-vanilla"` |
| `String` | `to_speech` | none | Turns the drink into words a customer would say. Use it in dialogue. Example: `recipe.to_speech()` gives `"hot espresso, topped with vanilla"` |
| `bool` | `matches` | `other_recipe: CoffeeRecipe` | True if both drinks are the same. Use it to compare what was served with what was ordered. Example: `if order.matches(served): ...` |

Internal: `_spoken`. The fields `_temp`, `_base`, `_milk`, `_topping` are private; read them through `to_key()` or `to_speech()`.

# OrderManager

`code/globals/order_manager.gd` — autoload. Holds the one order that is active right now. Call it from anywhere as `OrderManager`.

## Signals

| Signal | Arguments | When it fires |
|--------|-----------|---------------|
| `order_changed` | `recipe: String` | When an order is placed (carries its key) or cleared (carries `""`). |

## Functions

| Returns | Function | Arguments | What it does and when to use it |
|---------|----------|-----------|---------------------------------|
| `String` | `place_order` | `recipe_string: String = ""` | Sets the active order and returns its key. Leave the argument empty for a random drink. A key that is not valid logs a warning and becomes a random drink. Example: `OrderManager.place_order("cold-lungo-caramel")` |
| `bool` | `has_active_order` | none | True if a customer is waiting on a drink. Example: `if OrderManager.has_active_order(): ...` |
| `String` | `get_order_key` | none | The active coffee order as a key strting, or `""` if there is none. Use it for UI or comparing. Example: `label.text = OrderManager.get_order_key()` |
| `String` | `get_order_speech_dialogue` | none | The active order as spoken words, or `""` if there is none. Use it inside dialogue files. Example: `Customer: One {{OrderManager.get_order_speech_dialogue()}}, please.` |
| `bool` | `resolve_order` | `served_key: String` | Checks a served drink against the active order. Returns true if they match. It does not clear the order; call `clear_order()` after. Example: `var ok := OrderManager.resolve_order(cup.get_recipe())` |
| `void` | `clear_order` | none | Removes the active order. Call it when the customer leaves, served or not. Example: `OrderManager.clear_order()` |

Internal: `_order`.

# CustomerNPC

`code/entities/customer_npc/customer_npc.gd` — one customer at the counter. Handles their order, patience timer and dialogue. Is in the group `customer_npc`.

## Signals

| Signal | Arguments | When it fires |
|--------|-----------|---------------|
| `left_counter` | none | When the customer's last dialogue ends, just before they are removed. |

## Variables

| Type | Name | Default | What it is |
|------|------|---------|------------|
| `DialogueResource` | `dialogue_resource` | none | The dialogue file this customer speaks from. Must be set. |
| `float` | `patience_seconds` | `45.0` | How long they wait after ordering. |
| `Array[String]` | `allowed_coffees` | `[]` | If not empty, the customer always orders a random key from this list. |
| `String` | `ordered_drink` | `""` | The key of what they ordered. Read it with `get_ordered_drink()`. |

# PickableItem

`code/entities/items/pickable_item.gd` — anything the player can drag. Extends `Item`.

## Variables

| Type | Name | Default | What it is |
|------|------|---------|------------|
| `float` | `drag_radius` | `0.12` | Half the item's width. Used to stop it passing through walls and to find the surface under it. |
| `float` | `base_offset` | `0.0` | Distance from the item's origin down to its bottom. `0` if the origin is at the base. |

## Functions (NOTE: these are all inherited from Item if anything needs)

| Returns | Function | Arguments | What it does and when to use it |
|---------|----------|-----------|---------------------------------|
| `bool` | `can_add` | `item: Item` | True if this item accepts the other one. False by default; override it in a subclass. Example: `if cup.can_add(topping): ...` |
| `bool` | `add` | `item: Item` | Attaches the other item if `can_add` allows it. Returns true if it worked. Example: `cup.add(topping)` |
| `Array[StringName]` | `get_signature` | none | The list of ids this item stands for. Example: `item.get_signature()` gives `[&"caramel"]` for a caramel topping |
| `bool` | `matches` | `expected: Array[StringName]` | True if the item's signature equals the list, in any order. Example: `item.matches([&"caramel"])` |
| `void` | `set_physics_enabled` | `to: bool` | Turns gravity on or off for the item. Example: `item.set_physics_enabled(false)` |
| `void` | `place_upright_at` | `world_pos: Vector3` | Puts the item at a world position, upright and frozen. Example: `cup.place_upright_at(marker.global_position)` |
| `void` | `place_upright_transform` | `xform: Transform3D` | Same as `place_upright_at`, using a transform's position. Example: `cup.place_upright_transform(marker.global_transform)` |
| `void` | `snap_to_surface` | `xz_hint: Vector3 = Vector3.ZERO`, `max_drop: float = 3.0` | Drops the item straight down onto the table or counter under it. Leave the hint empty to use its current position. Example: `cup.snap_to_surface()` |

# ShelfTopping

`code/entities/items/shelf_topping.gd` — a topping that lives on a shelf and always returns there. Extends `PickableItem`. Is in the group `shelf_toppings`.

## Variables

| Type | Name | Default | What it is |
|------|------|---------|------------|
| `Vector3` | `home_local` | `Vector3.ZERO` | The topping's resting spot, relative to its shelf. Set it with `set_home_local()`. |

## Functions

| Returns | Function | Arguments | What it does and when to use it |
|---------|----------|-----------|---------------------------------|
| `void` | `set_home_local` | `local_pos: Vector3` | Sets the resting spot, relative to the shelf. Use this one when spawning. Example: `topping.set_home_local(Vector3(0.1, 0.08, 0))` |
| `void` | `set_home` | `transform: Transform3D` | Sets the resting spot from a world transform. Use it if you only have a world position. Example: `topping.set_home(marker.global_transform)` |
| `void` | `snap_home` | none | Sends the topping back to its resting spot, upright and still. Call it after any drop. Example: `topping.snap_home()` |
| `void` | `begin_drag` | none | Gets the topping ready to be dragged: turns off its collisions and gravity. Called by the camera when grabbed. Example: `topping.begin_drag()` |
| `bool` | `try_apply_to_cup` | `cup: CoffeeCup` | Adds this topping to the cup, then goes home. Returns false if the cup refuses it. Example: `if topping.try_apply_to_cup(cup): ... |

