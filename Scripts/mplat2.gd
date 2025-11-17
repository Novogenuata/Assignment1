extends CharacterBody3D

@export var speed: float = 2.0
@export var distance: float = 7.0
var direction := -1  
var start_pos: Vector3

func _ready():
	start_pos = global_transform.origin  

func _physics_process(delta):
	velocity.x = speed * direction
	velocity.y = 0
	velocity.z = 0
	move_and_slide()  


	var traveled = global_transform.origin.x - start_pos.x
	if traveled > 0:  
		direction = -1
	elif traveled < -distance: 
		direction = 1
