extends Area2D

func _input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
			EventBus.interaction__cooking_start_button_clicked.emit(self)
			print_debug("clicked")
