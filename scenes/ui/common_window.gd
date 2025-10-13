extends Node2D

func _ready() -> void:
	_reset()
	EventBus.send_system_message.connect(_on_send_system_message)


func show_text(text, duration):
	$title_center.text = text
	visible = true
	await get_tree().create_timer(duration).timeout
	visible = false
	
func _reset():
	$title.text = ""
	$message.text = ""
	$neko.visible = false
	$neko/eye_heart.visible = false
	$neko/eye_normal.visible = false

	
	
func _on_send_system_message(message:String, duration:float):
	print_debug("_on_send_system_", message, duration)
	visible = true
	$message.text = tr(message)
	await get_tree().create_timer(duration).timeout
	_reset()
	visible = false
