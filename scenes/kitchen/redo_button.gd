extends GadgetButton

func _ready():
	EventBus.ramen_incoming.connect(_on_ramen_incoming)
	EventBus.connect("finish_card_play", _on_finish_card_play)
	visible = false
	
func clicked_action():
	#override
	var go_to_scoreing =false
	EventBus.finish_card_play.emit(go_to_scoreing)
	visible = false

func _on_ramen_incoming():
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	visible = true

func _on_finish_card_play(x):
	visible = false
