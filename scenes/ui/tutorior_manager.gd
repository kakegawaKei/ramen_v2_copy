extends Node2D

var activated = false

var tutorior_active:
	get():
		return GameSetting.tutorial_active
		

func start_tutorior():
	activated = true
	#step1
	lock("PLAY_CARD")
	InteractionController.drawcard(InteractionController.DrawTiming.REFILL)
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$play.visible = true
	await EventBus.card_plaied
	$play.visible = false
	
	#step2
	lock("TRASH")
	InteractionController.drawcard(InteractionController.DrawTiming.REFILL)
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$trash.visible = true
	await EventBus.card_trashed
	unlock()
	$trash.visible = false
	
	#step3
	lock("PLAY_CARD")
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$play.visible = true
	await EventBus.card_plaied
	$play.visible = false
	
	#step4
	lock("EFFECT")
	InteractionController.drawcard(InteractionController.DrawTiming.REFILL)
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$effect.visible = true
	await EventBus.show_overlay_effect_icon
	await get_tree().create_timer(GameSetting.aBeat*4).timeout
	$effect.visible = false
	
	#step5
	lock("PLAY_CARD")
	$play.visible = true
	await EventBus.card_plaied
	$play.visible = false
	
	#step5
	lock("SERVE")
	$serve.visible = true
	await EventBus.finish_card_play
	$serve.visible = false
	unlock()
	
func tutorior_boss():
	#step5
	$boss.visible = true
	await EventBus.finish_card_play
	$boss.visible = false
	

func lock(key):
	match key:
		"PLAY_CARD":
			%CardTrashArea.lock(true)
			%PlayArea.lock(false)
			%RamenFinishingButton.lock(true)
			%RedoButton.lock(true)
		"TRASH":
			%CardTrashArea.lock(false)
			%PlayArea.lock(true)
			%RamenFinishingButton.lock(true)
			%RedoButton.lock(true)
		"EFFECT":
			%CardTrashArea.lock(true)
			%PlayArea.lock(true)
			%RamenFinishingButton.lock(true)
			%RedoButton.lock(true)
		"SERVE":
			%CardTrashArea.lock(true)
			%PlayArea.lock(true)
			%RamenFinishingButton.lock(false)
			%RedoButton.lock(true)

func unlock():
	%CardTrashArea.lock(false)
	%PlayArea.lock(false)
	%RamenFinishingButton.lock(false)
	%RedoButton.lock(false)
