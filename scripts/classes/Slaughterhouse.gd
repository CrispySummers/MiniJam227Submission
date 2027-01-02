extends Node2D
class_name Slaughterhouse


@export var mutton_per_mass: float = 0.5

func _ready() -> void:
	add_to_group("slaughterhouse")
	$Entrance.body_entered.connect(_on_entrance_body_entered)

func _on_entrance_body_entered(body: Node2D) -> void:
	# Ignore normal sheep only process ones marked for slaughter!
	if not (body is Sheep and body.is_marked_for_slaughter()):
		return

	var mutton_gained: float = body.mass * mutton_per_mass

	if not PlayerState.stock.has(PlayerState.Commodities.Mutton):
		PlayerState.stock[PlayerState.Commodities.Mutton] = 0.0

	PlayerState.stock[PlayerState.Commodities.Mutton] += mutton_gained
	print("Slaughtered ", body.name, " | Stock: ", PlayerState.stock)

	body.kill()
