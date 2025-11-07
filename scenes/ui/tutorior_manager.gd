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
	await get_tree().create_timer(GameSetting.aBeat*5).timeout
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
	
func tutorior_fever():
	show_item($fever,true)
	#await EventBus.customer_incoming
	#$"fever/1/arrow".visible = false
	#$"fever/1/star".visible = false
	#$"fever/2".visible = false
	InteractionController.set_state(InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE)
	await EventBus.click_somewhere
	InteractionController.set_state(InteractionController.State.EVENT)
	show_item($fever,false)
	GameState.deck.add_cards_at_front(GameSetting.tutorior_card_set_3)
	return
	
func tutorior_skill():
	var state = InteractionController.state
	show_item($skill,true)
	InteractionController.set_state(InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE)
	#await EventBus.customer_incoming
	#$"fever/1/arrow".visible = false
	#$"fever/1/star".visible = false
	#$"fever/2".visible = false
	await EventBus.click_somewhere
	show_item($skill,false)
	InteractionController.set_state(state)
	return
	
func tutorior_t2():
	var state = InteractionController.state
	InteractionController.set_state(InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE) 
	
	
	show_item($refill,true)
	await EventBus.click_somewhere
	show_item($refill,false)
	
	show_item($turn2,true)
	await EventBus.click_somewhere
	show_item($turn2,false)
	
	show_item($redo,true)
	await EventBus.click_somewhere
	show_item($redo,false)
	InteractionController.set_state(state)
	return
	
func show_item(target:Node2D,is_visible):
	
	target.visible = is_visible
	
	if not is_visible:
		return
		
	for group in target.get_children():
		group.visible = false
			
	for group in target.get_children():
		group.visible = true
		#for item in group.get_children():
			#item.visible = false
		
		var star = group.find_child("star")
		
		if star:
			for i in range(3):
				#star.visible = true
				star.modulate.a = 0.2
				await get_tree().create_timer(GameSetting.aBeat/2).timeout
				star.modulate.a = 1
				await get_tree().create_timer(GameSetting.aBeat/2).timeout
				
				#if i == 0:
					#for item in group.get_children():
						#item.visible = true
						
			star.modulate.a = 1
		#for item in group.get_children():
					#item.visible = true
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
		"ALL":
			%CardTrashArea.lock(true)
			%PlayArea.lock(true)
			%RamenFinishingButton.lock(true)
			%RedoButton.lock(true)

func unlock():
	%CardTrashArea.lock(false)
	%PlayArea.lock(false)
	%RamenFinishingButton.lock(false)
	%RedoButton.lock(false)
