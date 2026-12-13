extends CharacterBody3D

@export var movement_speed : float = 4.0
@export var mouse_sensitivity : float = 0.005
@export var joypad_sensitivity: float = 2.0 
@export var ray_length : float = 2.0

@onready var head : Node3D = $Head
@onready var camera : Camera3D = $Head/Camera3D
@onready var ray: RayCast3D = $Head/InteractRay

var invert_y: bool = false

func _ready() -> void:
	SettingsManager.control_settings_changed.connect(_on_control_settings_changed)
	_on_control_settings_changed(
		SettingsManager.get_mouse_sensitivity_percent() / 100.0,
		SettingsManager.get_joypad_sensitivity_percent() / 100.0,
		SettingsManager.is_invert_y_enabled()
	)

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
			
		#All of the raycast logic for interaction
		if event.is_action_pressed("interact"):
			
			var object: Node3D
			var mouse_pos: Vector2 = get_viewport().get_mouse_position()
			
			ray.target_position = camera.project_local_ray_normal(mouse_pos) * ray_length
			ray.force_raycast_update() 
			
			if ray.is_colliding():
				
				object = ray.get_collider()
				print(object)
			
				if object is InteractableComponent and object.has_method("interact"):
					object.interact()
			
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var vertical_direction := 1.0 if invert_y else -1.0
			#turns player horizontaly
			rotate_y(-event.relative.x * mouse_sensitivity)
			#turns head up and down
			head.rotate_x(event.relative.y * mouse_sensitivity * vertical_direction)
			#clamps the head so it doesnt rotate on itself
			head.rotation.x = clampf(head.rotation.x,deg_to_rad(-89.0),deg_to_rad(89.0))
	
# Basic joypad movement controls, put inside _process for smooth feel
func _process_joypad_movement(delta: float) -> void:
	var joypad_camera_input_dir_hor : float = Input.get_axis("cam_left","cam_right")
	var joypad_camera_input_dir_ver : float = Input.get_axis("cam_up","cam_down")
	var vertical_direction := 1.0 if invert_y else -1.0
	#turns player horizontaly with right joystick
	rotate_y(-joypad_camera_input_dir_hor * joypad_sensitivity * delta)
	#turns head up and down with right joystick
	head.rotate_x(joypad_camera_input_dir_ver * joypad_sensitivity * delta * vertical_direction)
	#clamps the head so it doesnt rotate on itself
	head.rotation.x = clampf(head.rotation.x,deg_to_rad(-89.0),deg_to_rad(89.0))

func _on_control_settings_changed(
	mouse_sensitivity_multiplier: float,
	joypad_sensitivity_multiplier: float,
	invert_y_enabled: bool
) -> void:
	mouse_sensitivity = 0.005 * mouse_sensitivity_multiplier
	joypad_sensitivity = 2.0 * joypad_sensitivity_multiplier
	invert_y = invert_y_enabled
