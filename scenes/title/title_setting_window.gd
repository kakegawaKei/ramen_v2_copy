extends Button

var opend_window

func _ready():
	button_down.connect(_on_button_down)
	
func _on_button_down() -> void:
	var window = load("res://scenes/ui/difficulty_window.tscn").instantiate()
	
	if opend_window:
		if is_instance_valid(opend_window):
			return
	
	get_parent().add_child(window)
	opend_window = window
