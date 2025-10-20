extends Area2D

var ignore_overlay = true

func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		print_debug("clicked")
		get_parent().get_parent().close()
