extends Node3D

@onready var temp_gauge = $Main_body/Temperature_gauge

var temp #coffee temperature

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for item in get_tree().get_nodes_in_group("coffee_machine_buttons"):
		item.button_pressed.connect(_on_button_pressed)



func _on_button_pressed(button_number: int) -> void:
	print("Pressed button %d" % button_number)
	match button_number:
		0: pass #time travel thingy
		1: temp = temp_gauge.raise_temp()
		#2: next_coffee()
		#3: prev_coffee()
		#4: make_cofee()
