extends Control

@onready var client_name_label: Label = $PanelContainer/ClientNameLabel
@onready var client_order_label: Label = $PanelContainer/ClientOrderLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_order(name: String, order: String):
	client_name_label.text = name;
	client_order_label.text = order;
