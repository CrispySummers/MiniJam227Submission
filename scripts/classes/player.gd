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

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shear"):
		try_shear_nearest_sheep()
	if event.is_action_pressed("slaughter"):
		try_mark_sheep_for_slaughter()

func try_shear_nearest_sheep() -> void:
	var nearest_sheep: Sheep = null
	var nearest_dist: float = INF

	for body in $ShearRange.get_overlapping_bodies():
		if body is Sheep and body.can_shear():
			var dist: float = global_position.distance_to(body.global_position)
			if dist < nearest_dist:
				nearest_dist = dist
				nearest_sheep = body

	if nearest_sheep == null:
		return

	var wool_taken: float = nearest_sheep.shear()
	if wool_taken <= 0.0:
		return

	if not PlayerState.stock.has(PlayerState.Commodities.Wool):
		PlayerState.stock[PlayerState.Commodities.Wool] = 0.0

	PlayerState.stock[PlayerState.Commodities.Wool] += wool_taken
	print("Stock: ", PlayerState.stock)

func try_mark_sheep_for_slaughter() -> void:
	var building: Node2D = get_tree().get_first_node_in_group("slaughterhouse")
	if building == null:
		print("No slaughterhouse in scene")
		return

	var nearest_sheep: Sheep = null
	var nearest_dist: float = INF

	for body in $ShearRange.get_overlapping_bodies():
		if body is Sheep and not body.is_marked_for_slaughter():
			var dist: float = global_position.distance_to(body.global_position)
			if dist < nearest_dist:
				nearest_dist = dist
				nearest_sheep = body

	if nearest_sheep != null:
		nearest_sheep.send_to_slaughter(building)
