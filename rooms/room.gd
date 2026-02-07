@tool
extends PanelContainer
class_name Room

# inputs
@export_multiline var room_name: String:
	get:
		var room_name_node = get_node_or_null("MarginContainer/Rows/RoomName")
		if room_name_node:
			return room_name_node.text
		else:
			return room_name
	set(value):
		room_name = value
		var room_name_node = get_node_or_null("MarginContainer/Rows/RoomName")
		if room_name_node:
			room_name_node.text = value
		

@export var room_description: String = "This is the description of the room":
	get:
		return $MarginContainer/Rows/RoomDescription.text
	set(value):
		$MarginContainer/Rows/RoomDescription.text = value
		room_description = value

var exits: Dictionary = {}
var items: Array[Item] = []

func connect_exit_locked(direction: String, room: Room):
	_connect_exit(direction, room, true)
	
func connect_exit_unlocked(direction: String, room: Room):
	_connect_exit(direction, room, false)


func _connect_exit(direction: String, room: Room, is_locked: bool = false):
	var exit_resource = Exit.new()
	exit_resource.room_1 = self
	exit_resource.room_2 = room
	exit_resource.room_2_is_locked = is_locked
	exits[direction] = exit_resource
	match direction:
		"west":
			room.exits["east"] = exit_resource
		"east":
			room.exits["west"] = exit_resource
		"north":
			room.exits["south"] = exit_resource
		"south":
			room.exits["north"] = exit_resource
		_:
			printerr("tried to connect invalid direction: %s", direction)


func add_item(item: Item):
	items.append(item)
	
func remove_item(item: Item):
	items.erase(item)


func get_full_description() -> String:
	var exit_string = ", ".join(PackedStringArray(exits.keys()))
	var full_description = PackedStringArray([
		get_room_description(),
		get_item_description(),
		get_exit_description(),
	])
	return "\n".join(full_description)

func get_exit_description() -> String:
	return "Exits: " + ", ".join(PackedStringArray(exits.keys()))
	
func get_room_description() -> String:
	return "You are now in: " + room_name + ". It is " + room_description	

func get_item_description() -> String:
	if items.size() == 0:
		return "No items to pickup."
	var item_names = []
	for item in items:
		item_names.append(item.item_name)
	return "Items: " + ", ".join(PackedStringArray(item_names))
