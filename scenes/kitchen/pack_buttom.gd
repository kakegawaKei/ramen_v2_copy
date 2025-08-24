extends Area2D

#
#var deck
#func _ready():
	#var deck_card_list = GameState.run.make_deck_card_list()
	#
	
func _input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	
	if event is InputEventMouseButton and event.pressed:
		 #クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		EventBus.interaction__delete_button_clicked.emit()
		print_debug("clicked")
		
