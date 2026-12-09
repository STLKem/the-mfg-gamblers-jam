
# How to add items

- Create a new scene that inherits Item or PickableItem (this one is when we need to pick it up)
- Add a model for it and a collider, the collider is used both for the item to not clip through the objects 
and for the item to be able to be picked (for the PickableItem)
- Choose an appropriate (Pickable)Item id, the id is used to detect what items can be added to current one (basically it is for the system of combining toppings)
- You have 2 example objects in `entities/pickable_items/`, the `coffee_test.tscn` and `topping_test.tscn`.
