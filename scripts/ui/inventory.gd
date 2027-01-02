extends VBoxContainer
class_name Inventory

func _process(_delta: float) -> void:
	updateItemList()

func updateItemList() -> void:
	$"Item List".clear()
	
	for item_name in PlayerState.stock.keys():
		$"Item List".add_item(item_name + " " + PlayerState.stock.get(item_name))

func _on_sell_button_pressed() -> void:
	for index in $"Item List".get_selected_items():
		PlayerState.currency += PlayerState.stock.values()[index]
		PlayerState.stock.erase(PlayerState.stock.keys()[index])
