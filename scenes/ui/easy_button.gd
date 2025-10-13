extends GadgetButton
class_name EasyButton

@export var lable:="サンプル":
	set(x):
		$Label.text = x
	get():
		return $Label.text


func clicked_action():
	#override
	#var go_to_scoreing:=true
	#EventBus.finish_card_play.emit(go_to_scoreing)
	pass
