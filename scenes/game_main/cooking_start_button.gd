extends Area2D
@export var go_to_scoreing:=true

func _input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
			EventBus.finish_card_play.emit(go_to_scoreing)
			print_debug("clicked")
#
#func overlay_show():
	#
	#$overlay.text = get_desc()
#func overlay_hide():
	#$overlay.text = ""
