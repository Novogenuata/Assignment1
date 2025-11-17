extends PathFollow3D

@export var speed: float = 0.7
var time := 0.0
var last_position: Vector3

# Reference to the Area3D
@onready var area =$AnimatableBody3D 

func _ready():
	last_position = position

func _physics_process(delta: float) -> void:
	# Move along path
	time += delta * speed
	progress_ratio = pingpong(time, 1.0)

	# Compute delta movement
	var motion = position - last_position
	last_position = position

	# Move any players standing on the platform
	for body in area.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.move_and_slide(motion, Vector3.UP)
