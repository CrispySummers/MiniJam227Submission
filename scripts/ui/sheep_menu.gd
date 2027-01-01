extends VBoxContainer
class_name SheepMenu

var flock: Array[Sheep]

func _ready() -> void:
	for sheep: Sheep in get_tree().current_scene.find_children("*", "Sheep", true):
		flock.append(sheep)
	
	updateSheepList()

func updateSheepList() -> void:
	$"Sheep List".clear()
	
	for sheep in flock:
		$"Sheep List".add_item(sheep.name)

func _on_shear_button_pressed() -> void:
	for sheep_index in $"Sheep List".get_selected_items():
		var sheep = flock[sheep_index]
		var wool_taken = min(sheep.wool, 1.0)
		
		sheep.wool -= wool_taken
		
		if not PlayerState.stock.has(PlayerState.Commodities.Wool):
			PlayerState.stock.set(PlayerState.Commodities.Wool, 0)
		
		print(sheep.wool)
		
		PlayerState.stock.set(PlayerState.Commodities.Wool, PlayerState.stock.get(PlayerState.Commodities.Wool) + wool_taken)
		print(PlayerState.stock)
