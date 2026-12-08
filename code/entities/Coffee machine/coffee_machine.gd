extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for item in get_tree().get_nodes_in_group("coffee_machine_buttons"):
		item.button_pressed.connect(_on_button_pressed)
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_button_pressed(button_number: int) -> void:
	print("Pressed button %d" % button_number)
	match button_number:
		0: pass #time travel thingy
		1: pass
		2: pass
		3: pass
		4: pass
		5: pass
		6: pass 
