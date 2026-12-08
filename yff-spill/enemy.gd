extends CharacterBody3D

@onready var player = get_tree().get_first_node_in_group("player")

var speed = 3

func _process(float) -> void:
	if player:
			var direction = global_position.direction_to(player.global_position)

			direction.y = 0
			direction = direction.normalized()

			velocity.x = direction.x * speed
			velocity.z = direction.z * speed

			move_and_slide()
		


func _on_attack_range_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.take_damage()
