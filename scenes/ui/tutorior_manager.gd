extends Node2D

var activated = false

var tutorior_active:
	get():
		return GameSetting.tutorial_active
		

func _ready() -> void:
	if GameState.run:
		visible = true
		for c in get_children():
			c.visible = false
		
func start_tutorior():
	activated = true
	#step1
	lock("PLAY_CARD")
	InteractionController.drawcard(InteractionController.DrawTiming.REFILL)
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	show_item($play,true)
	await EventBus.card_plaied
	show_item($play,false)
	
	#step2
	lock("TRASH")
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	InteractionController.drawcard(InteractionController.DrawTiming.REFILL)
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	show_item($trash,true)
	await EventBus.card_trashed
	unlock()
	show_item($trash,false)
	
	#step3
	lock("EFFECT")
	await get_tree().create_timer(GameSetting.aBeat).timeout
	show_item($effect,true)
	await EventBus.show_overlay_effect_icon
	await get_tree().create_timer(GameSetting.aBeat*10).timeout
	show_item($effect,false)
	
	#step4
	lock("PLAY_CARD")
	await get_tree().create_timer(GameSetting.aBeat).timeout
	show_item($play,true)
	await EventBus.card_plaied
	show_item($play,false)
	
	
	#step5
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	InteractionController.drawcard(InteractionController.DrawTiming.REFILL)
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	lock("PLAY_CARD")
	show_item($play3,true)
	await EventBus.card_plaied
	show_item($play3,false)
	
	#step5
	lock("SERVE")
	show_item($serve,true)
	await EventBus.finish_card_play
	show_item($serve,false)
	unlock()
	
func tutorior_boss():
	#step5
	show_item($boss,true)
	await EventBus.finish_card_play
	show_item($boss,false)
	
func show_item(target:Node2D,is_visible):
	
	target.visible = is_visible
	
	if not is_visible:
		return
		
	for item in target.get_children():
		item.visible = false
			
	for item in target.get_children():
		item.visible = true
		
		var star = item.find_child("star")
		
		if star:
			for i in range(3):
				star.modulate.a = 0.5
				await get_tree().create_timer(GameSetting.aBeat/2).timeout
				star.modulate.a = 1
				await get_tree().create_timer(GameSetting.aBeat/2).timeout
			
			star.modulate.a = 1
		await get_tree().create_timer(GameSetting.aBeat*2).timeout
	
		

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
