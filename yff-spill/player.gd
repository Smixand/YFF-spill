extends CharacterBody3D


var speed = 5.0
const JUMP_VELOCITY = 4.5
const sensitivity = 0.01

var gun = "arms"

@onready var head = $Head
@onready var camera = $Head/Camera3D

@export var weapon : PackedScene
@export var bullet_scene : PackedScene

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func pickup_weapon(gun):
	var equip = weapon.instantiate()
	$Head/Camera3D/wppl.add_child(equip)
	equip.position = Vector3.ZERO	

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-60), deg_to_rad(80))

func _input(event):
	if event.is_action_pressed("run"):
		speed = 9
	if event.is_action_released("run"):
		speed= 5

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_pressed("ui_accept"):
		velocity.y = JUMP_VELOCITY
		
	

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir = Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
		
	move_and_slide()

func _process(delta:float) -> void:
	if Input.is_action_just_pressed("shoot"):
		if gun == "glock":
			var bullet = bullet_scene.instantiate()
			get_tree().current_scene.add_child(bullet)

			bullet.global_transform = $Head/Camera3D/wppl/BulletSpawn.global_transform
		


	
