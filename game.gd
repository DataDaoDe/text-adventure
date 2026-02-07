extends Control

@export var max_lines_remembered = 30

const Response 			= preload("res://input/response.tscn")
const InputResponse 		= preload("res://input/input_response.tscn")

var max_scroll_length := 0

@onready var command_processor = $CommandProcessor
@onready var history_rows = $Background/MarginContainer/Rows/GameInfo/Scroll/HistoryRows
@onready var scroll = $Background/MarginContainer/Rows/GameInfo/Scroll
@onready var scrollbar = scroll.get_v_scroll_bar()
@onready var room_manager = $RoomManager
@onready var starting_room = $RoomManager/Foyer
@onready var player = $Player

func _ready() -> void:
	scrollbar.changed.connect(handle_scrollbar_changed)
	max_scroll_length = scrollbar.max_value
	var starting_room_response = command_processor.initialize(starting_room, player)
	create_response(starting_room_response)
	
func handle_scrollbar_changed():
	if scroll.scroll_vertical != scrollbar.max_value:
		max_scroll_length = scrollbar.max_value
		scroll.scroll_vertical = max_scroll_length
	

func create_response(response_text: String) -> void:
	var response = Response.instantiate()
	response.text = response_text
	add_response_to_game(response)

func _on_line_edit_text_submitted(new_text: String) -> void:
	if new_text.is_empty():
		return
	var input_response = InputResponse.instantiate()
	var response = command_processor.process_command(new_text)
	input_response.set_text(new_text, response)
	add_response_to_game(input_response)
	

func add_response_to_game(response: Control):
	history_rows.add_child(response)
	forget_history_beyond_limit()

func forget_history_beyond_limit():
	var history_rows_child_count = history_rows.get_child_count()
	
	if history_rows_child_count > max_lines_remembered:
		var rows_to_forget = history_rows_child_count - 	max_lines_remembered
		for i in range(0, rows_to_forget):
			history_rows.get_child(i).queue_free()
