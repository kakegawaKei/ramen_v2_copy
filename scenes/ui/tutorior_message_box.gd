extends Area2D


func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		print_debug("clicked")
		EventBus.click_for_event.emit()
