extends Node

@export_file("*.csv") var stop_words_path = ""

var STOP_WORDS = ["the"]

var current_room = null
var player = null

func _onready() -> void:
	pass
	
func initialize(starting_room: Room, player) -> String:
	self.player = player
	return change_room(starting_room)


func process_command(input_line: String) -> String:
	var parsed_words: Array[String] = []
	for raw_word in input_line.to_lower().split(" "):
		var word = raw_word.strip_edges()
		if word.length() == 0 or word in STOP_WORDS:
			continue
		parsed_words.append(word)
	
	if parsed_words.is_empty():
		return "Error: no words were parsed"

	var cmd_word = parsed_words[0]
	var args = parsed_words.slice(1, parsed_words.size())
	match cmd_word:
		"go":
			return go_cmd(args)
		"take":
			return take_cmd(args)
		"use":
			return use_cmd(args)
		"drop":
			return drop_cmd(args)
		"inventory":
			return inventory_cmd()
		"help":
			return help_cmd()
		_:
			return "unrecognized command - please try again."

func change_room(new_room: Room) -> String:
	current_room = new_room
	return new_room.get_full_description()

func use_cmd(args: Array[String]) -> String:
	if args.size() == 0:
		return "Use what?"
	var second_word = args[0]
	if second_word == "":
		return "Use what?"
	else:
		for item in player.inventory:
			if second_word.to_lower() == item.item_name.to_lower():
				match item.item_type:
					Types.ItemTypes.KEY:
						for exit in current_room.exits.values():
							if exit.room_2 == item.use_value:
								exit.room_2_is_locked = false
								player.drop_item(item)
								return "You use %s to unlock a door to %s" % [item.item_name, exit.room_2.room_name]
						return "That item does not unlock any doors in this room."
					_:
						return "Error - tried to use an item with an invalid type."
		return "No match found."


func go_cmd(args: Array[String]) -> String:
	var second_word = args[0]
	if current_room.exits.keys().has(second_word):
		var exit = current_room.exits[second_word]
		if exit.is_other_room_locked(current_room):
			return "That exit is currently locked."

		var target_room = exit.get_other_room(current_room)
		var change_response = change_room(target_room)
		var response = PackedStringArray(["you go to %s." % second_word, change_response])
		return "\n".join(response)
	else:
		return "This room has no exits in that direction!"

func take_cmd(args: Array[String]) -> String:
	var second_word = args[0]
	if second_word == "":
		return "Take what?"
	else:
		for item in current_room.items:
			if second_word.to_lower() == item.item_name.to_lower():
				current_room.remove_item(item)
				player.take_item(item)
				return "You take the " + item.item_name
		return "There is no item like that in this room."

func inventory_cmd() -> String:
	return player.get_inventory_list()

func drop_cmd(args: Array[String]) -> String:
	if args.size() == 0:
		return "Drop what?"
	var second_word = args[0]
	for item in player.inventory:
		if item.item_name.to_lower() == second_word.to_lower():
			player.drop_item(item)
			current_room.add_item(item)
			return "You drop the " + item.item_name
	return "You don't have that item."

func help_cmd() -> String:
	var txt = "Commands:\n"
	txt += "go [location] 	=> move in the given direction\n"
	txt += "take [item] 	=> take, get or pickup an item.\n"
	txt += "drop [item] 	=> drop an item at your current location.\n"
	txt += "inventory 	=> view all the items in your inventory.\n"
	txt += "help 			=> see this help menu\n"
	return txt
