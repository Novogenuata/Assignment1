extends CharacterBody3D
@export var SPEED := 5.0
@export var JUMP_VELOCITY := 7
@export var MOUSE_SENSITIVITY := 0.003
@export var TILT_LIMIT := deg_to_rad(75)
@onready var pivot := $Pivot
@onready var camera := $Pivot/SpringArm3D/Camera3D

var yaw := 0.0
var pitch := 0.0
var was_on_floor := false 
var is_jumping_up := false

func _ready():
	$AnimationTree.active = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	yaw = rotation.y 

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * MOUSE_SENSITIVITY
		rotation.y = yaw
		pitch -= event.relative.y * MOUSE_SENSITIVITY
		pitch = clamp(pitch, -TILT_LIMIT, TILT_LIMIT)
		pivot.rotation.x = pitch

func _physics_process(delta):
	print("AnimationTree current state:", $AnimationTree.get("parameters/playback/current_node"))
	# Apply gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Jump input
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		is_jumping_up = true
	
	# Reset jumping up flag when upward velocity ends (start falling)
	if is_jumping_up and velocity.y <= 0:
		is_jumping_up = false

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_dir.length() > 0:
		var cam_basis: Basis = camera.global_transform.basis
		var forward: Vector3 = cam_basis.z
		var right: Vector3 = cam_basis.x
		var move_dir: Vector3 = (forward * input_dir.y + right * input_dir.x).normalized()
		velocity.x = move_dir.x * SPEED
		velocity.z = move_dir.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	# On landing, force AnimationTree to Idle state
	if not was_on_floor and is_on_floor():
		$AnimationTree.get("parameters/playback").travel("Idle")
	was_on_floor = is_on_floor()

	move_and_slide()
	animate()

func animate():
	var moving = abs(velocity.x) + abs(velocity.z) > 0.1
	var in_air = not is_on_floor()
	var jump_pressed_active = Input.is_action_just_pressed("ui_accept") or (velocity.y > 0 and in_air)
	print("anim params - moving:", moving, " in_air:", in_air, " isJumpPressed:", jump_pressed_active)
	$AnimationTree["parameters/conditions/isMoving"] = moving
	$AnimationTree["parameters/conditions/isNotMoving"] = not moving
	$AnimationTree["parameters/conditions/isNotGrounded"] = in_air
	$AnimationTree["parameters/conditions/isGrounded"] = not in_air
	$AnimationTree["parameters/conditions/isJumpPressed"] = jump_pressed_active
