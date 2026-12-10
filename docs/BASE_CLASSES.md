# Base Classes

This document describes how central data types are set up as base classes

# Overview



## Core principles

- **One definition per data type.** If two scripts need to agree on what a thing is
  (for example, what a drink is made of), that definition lives in one ref-counted class.
  Nobody else formats, splits or validates that data by hand.
- **Data classes hold data, globals hold state.** `CoffeeRecipe` describes *a* drink.
  `OrderManager` knows which drink is the *current order*.
- **Entities ask, they do not store.** A customer or UI element reads the order from the
  manager when it needs it, and does not keep a second copy as the source of truth.
- **No scene access.** A ref-counted class never touches nodes, signals on the bus, or
  autoloads. It only works on its own fields.

| Data | Owner | How to read it |
|------|-------|----------------|
| Valid ingredient ids | `CoffeeRecipe` constants | `CoffeeRecipe.TEMP`, `CoffeeRecipe.BASE`, `CoffeeRecipe.MILK`, `CoffeeRecipe.TOPPING` |
| The active order | `OrderManager` | `get_order_key()`, `get_order_speech_dialogue()`, signal `order_changed` |
| Copy of the active order for older UI | `CoffeeManager.coffee_needed` | Set by `OrderManager` only. Do not set it anywhere else. |
| What is in the cup | `CoffeeCup`, copied to `CoffeeManager.coffee_current` | `cup.get_recipe()` |
| Patience timer | `CustomerNPC` | `GlobalSignals.patience_updated` |

# CoffeeRecipe

`code/ref_counted/coffee_logic/coffee_recipe.gd`. One drink: temperature, base, milk, topping.

## Recipe keys

A recipe travels between scripts and signals as a string "key"

The format is: `temp-base[-milk][-topping]`

It is formatted with all lowercase letters and joined with `-`. 
Note that milk and topping are optional, if milk is blank, then milk defaults to cow milk
Examples: `hot-espresso`, `room-latte-vanilla` are the encodings for a hot espress and a room temperature latte with vanilla topping respectively

## CoffeeRecipe Function Calls

| Call | Returns | Use |
|------|---------|-----|
| `CoffeeRecipe.new(temp, base, milk, topping)` | `CoffeeRecipe` | Build from parts. All arguments are optional. |
| `CoffeeRecipe.recipe_from_key(key)` | `CoffeeRecipe` | Build from a key. Unknown ids are skipped with a warning. |
| `CoffeeRecipe.gen_random_recipe()` | `CoffeeRecipe` | Generates a random drink. |
| `is_valid()` | `bool` | True if every part is a known id and temperature and base are set, false otherwise. |
| `to_key()` | `String` | The key above, or `""` if temperature or base is missing. |
| `to_speech()` | `String` | A line for dialogue, such as `hot latte, topped with caramel`. |
| `matches(other)` | `bool` | True if both recipes produce the same key. |