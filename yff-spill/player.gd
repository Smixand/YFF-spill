extends CharacterBody3D

var health = 100
var speed = 5.0
const JUMP_VELOCITY = 4.5
const sensitivity = 0.01

var guneq = false
var reloading = false
var ammo = 12

var inventory = ["arms","arms","arms"]
var using="arms"

@onready var head = $Head
@onready var camera = $Head/Camera3D

@export var weapon : PackedScene
@export var flash : PackedScene
@export var bullet_scene : PackedScene

@export var bob_frequency = 2.0
@export var bob_amplitude = 0.04

@export var aim_speed = 8.0

var aiming = false
var normal_position: Vector3
var aim_position: Vector3

var bob_time = 0.0
var camera_start_position: Vector3

func _ready():
	normal_position = $Head/Camera3D/wppl.position
	aim_position = $Head/Camera3D/wppl_aim.position
	
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	camera_start_position = camera.position	

func take_damage():
	health = health - 15
	print(health)

func pickup_weapon(newitem):
	for x in range(inventory.size()):
		if inventory[x]=="arms":
			inventory[x]=newitem
			break
	print(inventory)

			
func inHand():
	for child in $Head/Camera3D/wppl.get_children():
		child.queue_free()
	if using == "pistol":
		var equip = weapon.instantiate()
		guneq = true
		$Head/Camera3D/wppl.add_child(equip)
		equip.position = Vector3.ZERO
	if using == "flashlight":
		var equip = flash.instantiate()
		guneq = true
		$Head/Camera3D/wppl.add_child(equip)
		equip.position = Vector3.ZERO
	#if using == "arms":
		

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
	if Input.is_action_just_pressed("item1"):
		if inventory[0] == "flashlight":
			using = "flashlight"
			inHand()
		elif inventory[0] == "pistol":
			using = "pistol"
			inHand()
		elif inventory[0] == "arms":
			using = "arms"
			inHand()
	if Input.is_action_just_pressed("item2"):
		if inventory[1] == "flashlight":
			using = "flashlight"
			inHand()
		elif inventory[1] == "pistol":
			using = "pistol"
			inHand()
		elif inventory[1] == "arms":
			using = "arms"
			inHand()
	if Input.is_action_just_pressed("item3"):
		if inventory[2] == "flashlight":
			using = "flashlight"
			inHand()
		elif inventory[2] == "pistol":
			using = "pistol"
			inHand()
		elif inventory[2] == "arms":
			using = "arms"
			inHand()
	if Input.is_action_just_pressed("uneqiup"):
		using = "arms"
		inHand()
	
	if velocity.length() > 0.1:
		bob_time += delta * bob_frequency
		camera.position.y = camera_start_position.y + sin(bob_time) * bob_amplitude
	else:
		camera.position.y = lerp(camera.position.y, camera_start_position.y, delta * 5.0)
	
	var target_tilt = 0.0

	if Input.is_action_pressed("tilt_left"):
		target_tilt = deg_to_rad(20)
	elif Input.is_action_pressed("tilt_right"):
		target_tilt = deg_to_rad(-20)

	camera.rotation.z = lerp(camera.rotation.z, target_tilt, delta * 5.0)
	
	if Input.is_action_just_pressed("shoot"):
		if guneq and ammo>0:
			var bullet = bullet_scene.instantiate()
			get_tree().current_scene.add_child(bullet)
			bullet.global_transform = $Head/Camera3D/wppl.global_transform
			$ShootSound.play()
			ammo = ammo - 1

	if Input.is_action_just_pressed("reload") and reloading==false:
		reload()
		
	if Input.is_action_pressed("aim"):
		aiming = true
	else:
		aiming = false

	if aiming:
		$Head/Camera3D/wppl.position = $Head/Camera3D/wppl.position.lerp(aim_position, delta * aim_speed)
	else:
		$Head/Camera3D/wppl.position = $Head/Camera3D/wppl.position.lerp(normal_position, delta * aim_speed)
		
		

func reload():
	reloading = true
	$ReloadSound.play()
	await get_tree().create_timer(3).timeout
	ammo = 12
	reloading = false
	
