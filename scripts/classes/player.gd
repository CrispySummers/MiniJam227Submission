extends CharacterBody2D
class_name player

@export var speed: float = 300
@export var acceleration: float = 1800
@export var friction: float = 2200

func _physics_process(delta: float) -> void:
	
	var inputDirection: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down")
	
	var target_velocity: Vector2 = inputDirection * speed
	
	if inputDirection != Vector2.ZERO:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	move_and_slide()
