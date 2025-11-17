extends StaticBody3D

@export var rotation_speed := 3.0  

func _physics_process(delta):

	rotate_z(rotation_speed * -delta)
