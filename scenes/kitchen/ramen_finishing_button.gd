extends GadgetButton

func _ready():
	EventBus.ramen_incoming.connect(_on_ramen_incoming)
	EventBus.connect("finish_card_play", _on_finish_card_play)
	visible = false
	
func clicked_action():
	#override
	if locked:
		return
		
	if not InteractionController.state in [InteractionController.State.CARD_PLAIED,InteractionController.State.PLAYING]:
		return
	if InteractionController.state == InteractionController.State.CARD_PLAIED:
		var s = await EventBus.interaction_state_change
		if not s == InteractionController.State.PLAYING:
			return
			
	var go_to_scoreing:=true
	EventBus.finish_card_play.emit(go_to_scoreing)
	visible = false

func _on_ramen_incoming():
	#await get_tree().create_timer(GameSetting.aBeat*1).timeout
	visible = true

func _on_finish_card_play(x):
	visible = false

var locked = false
func lock(is_lock):
	locked = is_lock
