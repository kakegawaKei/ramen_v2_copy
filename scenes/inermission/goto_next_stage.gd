extends GadgetButton


func clicked_action():
	#override
	if visible:
		if InteractionController.state != InteractionController.State.INTERMISSION:
			return
		GameState.set_state(GameState.State.ON_STAGE)

func _on_ramen_incoming():
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	visible = true

func _on_ramen_exit():
	visible = false
