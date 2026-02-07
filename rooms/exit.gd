extends Resource
class_name Exit

var room_1: Room = null
var room_1_is_locked: bool = false

var room_2: Room = null
var room_2_is_locked: bool = false


func is_other_room_locked(current_room: Room) -> bool:
	if current_room == room_1:
		return room_2_is_locked
	elif current_room == room_2:
		return room_1_is_locked
	else:
		printerr("The room you tried to find is not connected to this room.")
		return true

func get_other_room(current_room: Room):
	if current_room == room_1:
		return room_2
	elif current_room == room_2:
		return room_1
	else:
		printerr("The room you tried to find is not connected to this exit.")
