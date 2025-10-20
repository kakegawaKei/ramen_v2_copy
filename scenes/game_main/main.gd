extends Node2D

#
#@onready var board := $"../PuzzleBoard"
#@onready var ui := $"../UI"
var save_point

func _ready() -> void:
	# 1) ステージ開始処理
	# ループ開始（_ready 内で await は避け、deferred 呼び出し）
	call_deferred("loop")

	
func loop() -> void:
	await start_stage()
	
	await EventManager.trigger_stage_setup_ended(GameState.stage.stage_level)
	
	while not GameState.stage.is_finished():
		save_point = StageSavePoint.new()
		save_point.make()
		print_debug("make_save_point")
		await refill_hands()

		await pop_cusstomer_and_ramen()
		GameSetting.beat_mult = 1.0
		InteractionController.set_state(InteractionController.State.PLAYING)
		#調理終了を待つ
		var go_to_scoreing = await EventBus.finish_card_play
		InteractionController.set_state(InteractionController.State.IDLE)
		
		if go_to_scoreing:
			#調理演出の終了を待つ
			$/root/Main/negi_machine.visible = false
			await GameState.current_ramen.finishing()
			#await get_tree().create_timer(GameSetting.aBeat).timeout
			$/root/Main/negi_machine.visible = true
			await get_tree().create_timer(GameSetting.aBeat*1).timeout
			#GameState.current_ramen.find_child("hand").visible = true	
			GameState.current_ramen.finazile()
			await get_tree().create_timer(GameSetting.aBeat*1).timeout
			#await get_tree().create_timer(GameSetting.aBeat*2).timeout
			GameState.current_customer.show_ramen()
			await get_tree().create_timer(GameSetting.aBeat*2).timeout
			await GameState.current_customer.eat()
			
			if not InteractionController.is_fast_forward():
				InteractionController.set_state(InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE)
				await EventBus.click_somewhere
			InteractionController.set_state(InteractionController.State.IDLE)
			GameState.current_ramen.visible = false
			EventBus.ramen_exit.emit()
		
		# 3) 評価
		#var score := 
			await scoreing(GameState.current_customer, GameState.current_ramen)
			#ui.show_evaluation(score)

			await get_tree().create_timer(GameSetting.aBeat*4).timeout
		else:
			#巻き戻し
			save_point.back_to_point()
			GameSetting.beat_mult = 16
			EventBus.ramen_exit.emit()
				
		await exit_custmer(go_to_scoreing)
		
	InteractionController.set_state(InteractionController.State.STAGE_RESULT)
	await end_stage()
	InteractionController.set_state(InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE)
	await EventBus.click_somewhere
	
	if not GameState.stage.is_cleared():
		print_debug("Game Over")
		return
		
	#ステージクリア時の処理
	GameState.run.inc_stage()
	if GameState.run.run_cleared():
		EventBus.send_system_message.emit("GAME CLEARED",1000)
	else:	
		print_debug("Stage cleared")
		GameState.set_state(GameState.State.INTERMISSION)
	
		
		
	
func start_stage() -> void:
	InteractionController.set_state(InteractionController.State.IDLE)
	
	await get_tree().create_timer(GameSetting.aBeat).timeout
	# ステージ初期化処理
	var stage = Stage.new()
	stage.init("stage_id", GameState.run.stage_idx)
	GameState.set_stage(stage)
	EventBus.stage_initialized.emit()
	
	var deck := Deck.new()
	deck.init()
	GameState.set_deck(deck) 
	GameState.skill_manager().init()
	
	await get_tree().create_timer(GameSetting.aBeat).timeout
	

	GameState.skill_manager().start_stage()
	EventBus.stage_start.emit()
	
	
	EventBus.stage_ui_setup.emit()
	for i in range(4):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	
	await refill_hands()
	for i in range(4):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	
func pop_cusstomer_and_ramen():
	
	#客来店
	var customer_card = load("res://scenes/card/customer_card.tscn").instantiate()
	var cd = GameState.stage.pop_customer_data()
	customer_card.set_data(cd)
	var customer = load("res://scenes/customer/customer.tscn").instantiate()
	customer.set_data(cd)
	
	
	EventBus.customer_approaching.emit(cd)
	var machine = $"/root/Main/boiler"
	machine.cook_ramen()
	for i in range(6):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	$"/root/Main/CustomerLocation".add_child(customer)
	GameState.new_customer(customer)
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	
	machine.door_open(true)
	
	for i in range(2):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	await machine.remove_ramen()
	#ラーメンをセット
	var ramen = load("res://scenes/ramen/ramen.tscn").instantiate()
	GameState.play_area().set_ramen(ramen)
	
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	GameState.play_area().put_draggable(customer_card)
	EventBus.customer_incoming.emit(cd)
	EventBus.ramen_incoming.emit()
	await get_tree().create_timer(GameSetting.aBeat).timeout
	ramen.find_child("hand").visible = false
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	#await get_tree().create_timer(GameSetting.aBeat).timeout

	await get_tree().create_timer(GameSetting.aBeat).timeout
	await GameState.skill_manager().customer_incoming()
	
	
	# fever bonus
	#if GameState.stage.is_fever():
		#await ramen.add_score_mult("fever", GameState.stage.get_fever_bonus())
		#await get_tree().create_timer(GameSetting.aBeat*1).timeout
	

func scoreing(customer:Customer,ramen:Ramen):
	
	#await get_tree().create_timer(GameSetting.aBeat*2).timeout
	#for card in GameState.play_area().get_toppings():
		#await card.move_to($/root/Main/toppingCardConsumePosition.global_position)
		#await get_tree().create_timer(GameSetting.aBeat*1).timeout
		#card.consume()
		#await get_tree().create_timer(GameSetting.aBeat*1).timeout
		#ramen.apply_topping(card)
		#await get_tree().create_timer(GameSetting.aBeat*2).timeout
	
	await GameState.skill_manager().calc_ramen_score_mult()

	#await ramen.flash()
	await ramen.show_score()
	
	await get_tree().create_timer(GameSetting.aBeat).timeout
	#GameState.stage.add_score(ramen.get_score())
	var is_clear = ramen.get_score() >= customer.data.target_score
	
		
	
	if is_clear:
		
		await customer.show_happy()
		await customer.show_tip()
		await get_tree().create_timer(GameSetting.aBeat).timeout	

		EventBus.fly_to.emit(customer.happy_sprite(),"review",GameSetting.aBeat)
		for i in range(2):
			await get_tree().create_timer(GameSetting.aBeat).timeout
		await GameState.stage.add_fever_lv(customer.data.reward_fever_lv)
		await GameState.skill_manager().customer_happy()

		await get_tree().create_timer(GameSetting.aBeat).timeout	
		EventBus.fly_to.emit(customer.tip_sprite(),"cash",GameSetting.aBeat)
		for i in range(2):
			await get_tree().create_timer(GameSetting.aBeat).timeout
		GameState.stage.get_tip(customer.data.tip)
	else:
		await GameState.skill_manager().customer_unhappy()
	GameState.stage.remember_result(customer.data,is_clear)
#
#func check_clear(score: Dictionary) -> bool:
	#return score.ok

func exit_custmer(go_to_scoreing):
	GameState.play_area().cleanup()
	GameState.cleanup_ramen()
	
	if go_to_scoreing:
		await EventManager.trigger_before_exit_custmer(GameState.stage.stage_level,GameState.current_customer.data.img_idx)
	
	GameState.cleanup_customer()
	#refill_hands()
	return
	
func refill_hands():
	var a = GameState.stage.get_num_initial_hand() - GameState.hands().cards.size()
	if a <= 0 :
		return
	for i in a:
		var timing
		if GameState.stage.current_customer_idx == 0:
			timing = InteractionController.DrawTiming.INITIAL_REFILL
		else:
			timing = InteractionController.DrawTiming.REFILL
			
		InteractionController.drawcard(timing)
		#await get_tree().create_timer(GameSetting.aBeat/4).timeout
		
		if i < a -1:
			await get_tree().create_timer(GameSetting.aBeat/4).timeout
		else:
			await get_tree().create_timer(GameSetting.aBeat).timeout
	return
		
	
func end_stage() -> void:
	await $/root/Main/result_window.pop()
