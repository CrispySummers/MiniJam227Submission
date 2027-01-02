extends RigidBody2D
class_name Sheep

enum Gender {
	Male,
	Female
}
@onready var Player = get_tree().current_scene.find_child("Player", true, false)
@onready var PlayerCollision1 = get_tree().current_scene.find_child("CollisionLevel1", true, false)
#@onready var WolfCollision1 = get_treecurrent_scene.find_child("", true, false)
#@onready var WolfCollision2 = get_treecurrent_scene.find_child("", true, false)
#@onready var Wolf = get_tree().current_scene.find_child("Wolf", true, false)
@export var gender: Gender
@export var age: float
@export var max_health: float = 100.0
@export var health: float = 100.0
@export var max_satiation: float = 100.0
@export var satiation: float = 100.0
@export var Fear: int = 5
@export var  WolfAwarenessRaiseNumber: int = 10
@export_custom(PROPERTY_HINT_NONE, "suffix: kg") var wool: float = 10.0
var CollisionOne = false
var CollisionTwo = false
var noise_texture: FastNoiseLite = FastNoiseLite.new()

signal died()

func _physics_process(delta: float) -> void:
	if PlayerCollision1.has_overlapping_areas:
		var random_force = Vector2(noise_texture.get_noise_2d(Time.get_ticks_msec(), 0), noise_texture.get_noise_2d(0, Time.get_ticks_msec())) * 400000
		self.apply_central_force(random_force * max(Fear*0.07, 1))
	else:
		var random_force = Vector2(noise_texture.get_noise_2d(Time.get_ticks_msec(), 0), noise_texture.get_noise_2d(0, Time.get_ticks_msec())) * 2000000
		self.apply_central_force(random_force * max(Fear*0.05, 1))
	
	age += delta
	health = clampf(health, 0, max_health)
	
	if satiation <= 0:
		health -= 1.0 * delta
	
	if health <= 0:
		kill()
	if randf() * Fear <= 8:
		Attack()
	satiation = clampf(satiation, 0, max_satiation)
	satiation -= 1.0 * delta
	
	wool = clamp(wool, 0, 0.1 * mass)
	wool += 0.1 * delta
	#Awareness = WolfCollision1.get_overlapping_areas.size() * WolfAwarenessRaiseNumber

func kill() -> void:
	died.emit()
	queue_free()
func Attack() -> void:
	if PlayerCollision1.has_overlapping_areas:
		Player.health -=100 * Fear
func AttackWolf() -> void:
	pass
	#if WolfCollision1.has_overlapping_areas:
		#Wolf.health -=round(randf(),2) * Fear


	pass # Replace with function body.
