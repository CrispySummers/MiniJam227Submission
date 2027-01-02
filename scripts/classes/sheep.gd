extends RigidBody2D
class_name Sheep

enum Gender {
	Male,
	Female
}

enum BehaviorState {
	ROAMING,
	GRAZING,
	GOING_TO_SLAUGHTER
}

enum WoolState {
	SHEARED,
	WOOLLY
}

@export var age: float = 0.0
@export var max_health: float = 100.0
@export var health: float = 100.0
@export var max_satiation: float = 100.0
@export var satiation: float = 100.0
@export_custom(PROPERTY_HINT_NONE, "suffix: kg") var wool: float = 10.0

@export var gene: Gene
@export var gender: Gender
@export var breeding_timer: Timer
@export var sheep_scene: PackedScene

@export_group("Roaming & Grazing")
@export var roam_speed: float = 85.0
@export var arrive_distance: float = 20.0
@export var screen_margin: float = 130.0
@export_range(0.0, 1.0) var graze_chance: float = 0.7
@export var min_graze_time: float = 2.0
@export var max_graze_time: float = 4.0
@export var hunger_rate: float = 1.0
@export var satiation_from_grass: float = 8.0
@export var wool_from_grass: float = 2.0
@export_range(0.1, 1.0) var shear_ready_ratio: float = 0.8
@export var debug_logs: bool = true

var behavior_state: BehaviorState = BehaviorState.ROAMING
var wool_state: WoolState = WoolState.WOOLLY
var target_position: Vector2
var graze_timer: float = 0.0
var slaughterhouse: Node2D = null

signal died()
signal wool_state_changed(new_state: WoolState)

func _ready() -> void:
	# Match initial wool_state to starting wool amount
	set_wool_state(WoolState.WOOLLY if is_wool_ready() else WoolState.SHEARED)
	pick_new_target()

func _physics_process(delta: float) -> void:
	match behavior_state:
		BehaviorState.ROAMING:
			handle_roaming(delta)
		BehaviorState.GRAZING:
			handle_grazing(delta)
		BehaviorState.GOING_TO_SLAUGHTER:
			handle_going_to_slaughter(delta)

	update_stats(delta)

func handle_roaming(delta: float) -> void:
	var to_target: Vector2 = target_position - global_position

	if to_target.length() <= arrive_distance:
		if randf() < graze_chance:
			start_grazing()
		else:
			debug_log("Moving on")
			pick_new_target()
		return

	var desired_velocity: Vector2 = to_target.normalized() * roam_speed
	linear_velocity = linear_velocity.lerp(desired_velocity, 5.0 * delta)

func start_grazing() -> void:
	behavior_state = BehaviorState.GRAZING
	graze_timer = randf_range(min_graze_time, max_graze_time)
	# TODO: Check for real grass tile/node here later when we have proper art
	debug_log("Eating grass")

func handle_grazing(delta: float) -> void:
	linear_velocity = linear_velocity.lerp(Vector2.ZERO, 6.0 * delta)

	# Placeholder grass eating: restores satiation AND grows wool
	satiation = clampf(satiation + satiation_from_grass * delta, 0.0, max_satiation)
	grow_wool(wool_from_grass * delta)

	graze_timer -= delta
	if graze_timer <= 0.0:
		debug_log("Done eating")
		pick_new_target()

func pick_new_target() -> void:
	var bounds: Rect2 = get_viewport_rect().grow(-screen_margin)
	target_position = Vector2(
		randf_range(bounds.position.x, bounds.end.x),
		randf_range(bounds.position.y, bounds.end.y)
	)
	behavior_state = BehaviorState.ROAMING
	debug_log("Roaming")

func update_stats(delta: float) -> void:
	age += delta

	if behavior_state != BehaviorState.GRAZING:
		satiation = clampf(satiation - hunger_rate * delta, 0.0, max_satiation)

	if satiation <= 0.0:
		health = clampf(health - 1.0 * delta, 0.0, max_health)

	if health <= 0.0:
		kill()

func get_max_wool() -> float:
	return 0.1 * mass

func is_wool_ready() -> bool:
	return wool >= get_max_wool() * shear_ready_ratio

func grow_wool(amount: float) -> void:
	wool = clampf(wool + amount, 0.0, get_max_wool())
	if wool_state == WoolState.SHEARED and is_wool_ready():
		set_wool_state(WoolState.WOOLLY)

func can_shear() -> bool:
	return wool_state == WoolState.WOOLLY

func shear() -> float:
	if not can_shear():
		debug_log("Not ready to shear")
		return 0.0

	var wool_taken: float = wool
	wool = 0.0
	set_wool_state(WoolState.SHEARED)
	debug_log("Sheared")
	return wool_taken

func set_wool_state(new_state: WoolState) -> void:
	if wool_state == new_state:
		update_wool_visual()
		return

	wool_state = new_state
	update_wool_visual()
	wool_state_changed.emit(wool_state)
	debug_log(WoolState.keys()[wool_state])

func update_wool_visual() -> void:
	# Temporary visual cue until separate woolly/sheared sprites exist
	if is_marked_for_slaughter():
		return
	if has_node("Sprite"):
		$Sprite.modulate = Color.WHITE if wool_state == WoolState.WOOLLY else Color(0.92, 0.78, 0.78)

func kill() -> void:
	debug_log("Died")
	died.emit()
	queue_free()

func _on_breeding_timer_timeout() -> void:
	self.reproduce(self)

func reproduce(mate: Sheep) -> void:
	# Safety guard while sheep_scene isn't assigned in sheep.tscn
	if sheep_scene == null or gene == null or mate.gene == null:
		return

	var new_gene = gene.combine(mate.gene).mutate()

	var sheep = sheep_scene.instantiate()
	add_sibling(sheep)

	sheep.gene = new_gene

	if randf() < 0.5:
		sheep.gender = Gender.Female
	else:
		sheep.gender = Gender.Male

	sheep.position = self.position

func debug_log(message: String) -> void:
	if debug_logs:
		print("[%s] %s" % [name, message])

func is_marked_for_slaughter() -> bool:
	return behavior_state == BehaviorState.GOING_TO_SLAUGHTER

func send_to_slaughter(building: Node2D) -> void:
	slaughterhouse = building
	behavior_state = BehaviorState.GOING_TO_SLAUGHTER
	if has_node("Sprite"):
		$Sprite.modulate = Color(1.0, 0.5, 0.5) # red = marked
	debug_log("Heading to slaughter")

func handle_going_to_slaughter(delta: float) -> void:
	if not is_instance_valid(slaughterhouse):
		pick_new_target()
		return

	var to_building: Vector2 = slaughterhouse.global_position - global_position
	var desired_velocity: Vector2 = to_building.normalized() * roam_speed
	linear_velocity = linear_velocity.lerp(desired_velocity, 5.0 * delta)
