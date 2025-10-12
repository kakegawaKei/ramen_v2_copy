class_name GadgetButton 
extends Area2D


func clicked_action():
	#override
	#var go_to_scoreing:=true
	#EventBus.finish_card_play.emit(go_to_scoreing)
	pass
	

func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		print_debug("clicked")
		clicked_action()

func overlay_show():	
	$focused.visible = true
	
func overlay_hide():
	$focused.visible = false
