extends CharacterBody3D

@export var movement_speed : float = 4.0
@export var mouse_sensitivity : float = 0.005
@export var joypad_sensitivity: float = 2.0 

@onready var head : Node3D = $Head
@onready var raycast = $Head/RayCast3D


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	#the Input.get_vector takes the inputs in this order "negative x, positive x, negative y, positive y"
	var input_dir : Vector2 = Input.get_vector("left","right","forward","backwards")
	
	#Created a function to keep _process tidy
	_process_joypad_movement(delta)
	
	#we convert the vector2 to 3 since its a 3d game, transform.basis represents the player's orientation and scale
	var dir : Vector3 = transform.basis * Vector3( input_dir.x, 0.0, input_dir.y )
	
	velocity.x = dir.x * movement_speed
	velocity.z = dir.z * movement_speed
	
	#pretty self explanatory
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	#if escape is pressed then exit the locked mouse state
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	#re-click to lock in mouse
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			#turns player horizontaly
			rotate_y(-event.relative.x * mouse_sensitivity)
			#turns head up and down
			head.rotate_x(-event.relative.y * mouse_sensitivity)
			#clamps the head so it doesnt rotate on itself
			head.rotation.x = clampf(head.rotation.x,deg_to_rad(-89.0),deg_to_rad(89.0))

	# Detects if the player is hovering over the NPC node and prints a statement when the left mouse button is clicked.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if raycast.is_colliding():
			var hit_object = raycast.get_collider()
			if hit_object is Node3D and hit_object.name == "NPCBody3D":
				print("Ow!")

	
# Basic joypad movement controls, put in _process for smooth feel
func _process_joypad_movement(delta: float) -> void:
	var joypad_camera_input_dir_hor : float = Input.get_axis("cam_left","cam_right")
	var joypad_camera_input_dir_ver : float = Input.get_axis("cam_up","cam_down")
	#turns player horizontaly with right joystick
	rotate_y(-joypad_camera_input_dir_hor * joypad_sensitivity * delta)
	#turns head up and down with right joystick
	head.rotate_x(-joypad_camera_input_dir_ver * joypad_sensitivity * delta)
	#clamps the head so it doesnt rotate on itself
	head.rotation.x = clampf(head.rotation.x,deg_to_rad(-89.0),deg_to_rad(89.0))
