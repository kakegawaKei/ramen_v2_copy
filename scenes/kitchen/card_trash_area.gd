extends DraggingArea

var type = CardPlace.Type.TRASH

func put_draggable(card, initial_position= global_position):
	pass
	GameState.stage.pay_draw_cost()

	await GameState.skill_manager().after_trash(card)
	#card.queue_free()
	
	InteractionController.drawcard(InteractionController.DrawTiming.TRASH)

func can_put_draggable(card):
	
	if not GameState.stage.can_pay_trash_cost():
		EventBus.send_system_message.emit("CANT_PAY_DRAW_COST", GameSetting.aBeat*4)
		return false
	return true
	
