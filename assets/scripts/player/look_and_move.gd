extends CharacterBody3D

@onready var cam = $Camera3D
@export var SPEED = 2.0
@export var CAMERA_SENS = 0.003
@export var JUMP_VELOCITY = 4
@export var STEP_DISTANCE = 2.0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var last_position
var current_traveled_distance = 0

signal step_taken()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	last_position = global_position
	
func _input(event):
	if event.is_action_pressed("quit"): get_tree().quit()
	if event is InputEventMouseMotion:
		rotation.y -= event.relative.x * CAMERA_SENS
		rotation.x -= event.relative.y * CAMERA_SENS


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	current_traveled_distance += abs(global_position.x - last_position.x)
	current_traveled_distance += abs(global_position.z - last_position.z)
	last_position = global_position
	
	if current_traveled_distance >= STEP_DISTANCE:
		current_traveled_distance -= STEP_DISTANCE
		step_taken.emit()
	
	# gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	# jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	# input direction and movement
	var input_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	print(input_direction)
	var direction = transform.basis * Vector3(input_direction.x, 0, input_direction.y).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	move_and_slide()
