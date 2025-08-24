extends Control

func _ready() -> void:
	EventBus.send_system_message.connect(_on_send_system_message)
	
	
func _on_send_system_message(message:String, duration:float):
	print_debug("_on_send_system_", message, duration)
	$Label.text = message
	await get_tree().create_timer(duration).timeout
	$Label.text = ""
