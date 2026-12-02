extends Area3D

@export var speed = 40.0

func _physics_process(delta):
	global_position += -global_transform.basis.z * speed * delta
