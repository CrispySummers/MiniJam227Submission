extends RigidBody2D
class_name Sheep

@export var age: float
@export var max_health: float = 100.0
@export var health: float = 100.0
@export var max_satiation: float = 100.0
@export var satiation: float = 100.0
@export_custom(PROPERTY_HINT_NONE, "suffix: kg") var wool: float = 10.0

@export var gene: Gene
@export var gender: Gender

enum Gender {
	Male,
	Female
}

var noise_texture: FastNoiseLite = FastNoiseLite.new()

signal died()

@export var breeding_timer: Timer
@export var sheep_scene: PackedScene

func _on_breeding_timer_timeout() -> void:
	self.reproduce(self)

func _physics_process(delta: float) -> void:
	var random_force = Vector2(noise_texture.get_noise_2d(Time.get_ticks_msec(), 0), noise_texture.get_noise_2d(0, Time.get_ticks_msec())) * 1000000
	self.apply_central_force(random_force)
	
	age += delta
	health = clampf(health, 0, max_health)
	
	if satiation <= 0:
		health -= 1.0 * delta
	
	if health <= 0:
		kill()
	
	satiation = clampf(satiation, 0, max_satiation)
	satiation -= 1.0 * delta
	
	wool = clamp(wool, 0, 0.1 * mass)
	wool += 0.1 * delta

func kill() -> void:
	died.emit()
	queue_free()

func reproduce(mate: Sheep) -> void:
	var new_gene = gene.combine(mate.gene).mutate()
	
	var sheep = sheep_scene.instantiate()
	add_sibling(sheep)
	
	sheep.gene = new_gene
	
	var gender_probability = randf()
	
	if gender_probability < 0.5:
		sheep.gender = Gender.Female
	else:
		sheep.gender = Gender.Male
	
	sheep.position = self.position
