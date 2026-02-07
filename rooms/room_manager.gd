extends Node


func _ready() -> void:
	var key = Item.new()
	key.initialize("Key", Types.ItemTypes.KEY)
	key.use_value = $DoctorsStudy
	$Foyer.connect_exit_locked("east", $DoctorsStudy)
	$Foyer.connect_exit_unlocked("west", $LivingRoom)
	
	$LivingRoom.add_item(key)
