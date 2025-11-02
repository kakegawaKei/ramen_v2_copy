extends Label

var show = false

func _process(delta: float) -> void:
	if show:
		text = "FPS: %d" % Engine.get_frames_per_second()
	else:
		text = ""
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			show = not show
