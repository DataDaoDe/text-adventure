extends Node

var inventory: Array[Item] = []


func take_item(item: Item):
	inventory.append(item)
	
func drop_item(item: Item):
	inventory.erase(item)

func get_inventory_list() -> String:
	if inventory.size() == 0:
		return "No items in inventory."
	var items = []
	for item in inventory:
		items.append(item.item_name)
	return "Inventory Items: " + "\n".join(PackedStringArray(items))
