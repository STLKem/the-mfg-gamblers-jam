extends Control

var client_name: String
var client_order: String

@onready var client_order_label: Label = $PanelContainer/VBoxContainer/ClientOrderLabel

@onready var order_task: Control = $PanelContainer/VBoxContainer/OrderTask



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	order_task.set_order("Freddy Fazbear","Mechanical juice with Ice")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
