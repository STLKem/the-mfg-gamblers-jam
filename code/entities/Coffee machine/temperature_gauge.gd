extends MeshInstance3D

var temp: int = 0
@onready var needle = $Gauge_needle

@export var max_temp:int = 4
@export var needle_step: float = 60.0
@export var tween_time: float = 0.5
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func raise_temp() -> int:
	if temp == max_temp:
		temp = 0
	else:
		temp += 1
		
	move_needle(temp)
	return temp
	
func move_needle(temp:int):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	if temp == 0:
		tween.set_trans(Tween.TRANS_BOUNCE)
	else: 
		tween.set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(needle,"rotation_degrees",Vector3(0,0,-needle_step*temp), tween_time)
	
	
	
	
