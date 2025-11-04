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
	
	if GameState.run.check_event_flag("EV_TUTORIAL_SKILL") == 0 and GameSetting.tutorial_active and GameState.run.skill_id_list.size()>0:
		GameState.run.event_flag["EV_TUTORIAL_SKILL"] = 1
		await %TutoriorManager.tutorior_skill()
		
	
	var redo_count = 0
	var initial_loop = true
	while not GameState.stage.is_finished():
		save_point = StageSavePoint.new()
		save_point.make()
		print_debug("make_save_point")
		if GameSetting.tutorial_active and GameState.stage.stage_level == 1 and not %TutoriorManager.activated:
			pass
		else:
			await refill_hands()

		await pop_cusstomer_and_ramen(not initial_loop)
		
		if GameSetting.tutorial_active and GameState.stage.stage_level == 1 and GameState.current_customer.data.is_boss:		
			%TutoriorManager.tutorior_boss()
		elif GameSetting.tutorial_active and GameState.stage.stage_level == 1 and GameState.stage.customer_results.size()==1:	
			await %TutoriorManager.tutorior_t2()
			
		GameSetting.beat_mult = 1.0
		InteractionController.set_state(InteractionController.State.PLAYING)
		#調理終了を待つ
		if GameSetting.tutorial_active and GameState.stage.stage_level == 1 and not %TutoriorManager.activated:
			%TutoriorManager.start_tutorior()
		var go_to_scoreing = await EventBus.finish_card_play
		InteractionController.set_state(InteractionController.State.IDLE)
		
		var customer_result = null
		if go_to_scoreing:
			#調理演出の終了を待つ
			#await get_tree().create_timer(GameSetting.aBeat).timeout
			await serve_ramen()
		
		# 3) 評価
		#var score := 
			customer_result = await scoreing(GameState.current_customer, GameState.current_ramen)
			#ui.show_evaluation(score)

			await get_tree().create_timer(GameSetting.aBeat).timeout
			await get_tree().create_timer(GameSetting.aBeat).timeout
			
		else:
			#巻き戻し
			save_point.back_to_point()
			GameSetting.beat_mult = 16
			EventBus.ramen_exit.emit()
			redo_count += 1
				
		await exit_custmer(customer_result)
		initial_loop = false
	
	#ステージクリア判定
	if GameState.stage.is_cleared():
		if GameState.run.stage_idx == GameState.run.last_stage_idx:
			GameState.run.is_cleared = true
	else:
		GameState.run.is_game_over = true
		
	#リザルト画面
	InteractionController.set_state(InteractionController.State.STAGE_RESULT)
	await end_stage()
	InteractionController.set_state(InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE)
	await EventBus.click_somewhere
	
	await EventManager.trigger_end_stage()
	
	# stage resultの格納
	GameState.run.latest_stage_result = {}
	GameState.run.latest_stage_result["stage_lv"] = GameState.stage.stage_level
	GameState.run.latest_stage_result["redo_count"] = redo_count
	GameState.run.latest_stage_result["paid_draw_costs"] = GameState.stage.paid_draw_costs
	GameState.run.latest_stage_result["income"] = GameState.stage.income
	GameState.run.latest_stage_result["customer_results"] = []
	for cr in GameState.stage.customer_results:
		GameState.run.latest_stage_result["customer_results"].append(GameState.stage.customer_results[cr].create_savedata())
	
	#遷移先の判断
	GameState.run.inc_stage()
	if GameState.run.is_game_over:
		print_debug("game over")
		GameState.set_state(GameState.State.GAME_OVER)
	elif GameState.run.is_cleared:
		print_debug("game cleared")
		GameState.set_state(GameState.State.GAME_CLEARED)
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
	
	await get_tree().create_timer(GameSetting.aBeat).timeout
	GameState.skill_manager().init()
	

	GameState.skill_manager().start_stage()
	EventBus.stage_start.emit()
	
	
	EventBus.stage_ui_setup.emit()
	for i in range(4):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	
	if GameSetting.tutorial_active and GameState.stage.stage_level == 1:
		pass
	else:
		await refill_hands()
	for i in range(4):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	
func pop_cusstomer_and_ramen(skip_effect):
	
	#客来店
	var customer_card = load("res://scenes/card/customer_card.tscn").instantiate()
	var cd = GameState.stage.pop_customer_data()
	customer_card.set_data(cd)
	var customer = load("res://scenes/customer/customer.tscn").instantiate()
	customer.set_data(cd)
	
	
	var machine = %boiler
	
	if not skip_effect:
		EventBus.customer_approaching.emit(cd)
		machine.cook_ramen()
		for i in range(6):
			await get_tree().create_timer(GameSetting.aBeat).timeout
	print(GameState.run.stage_idx)
	print(GameState.stage.current_customer_idx)
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	%CustomerLocation.add_child(customer)
	GameState.new_customer(customer)
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	GameState.play_area().set_customer_card(customer_card)
	
	machine.door_open(true)
	
	for i in range(2):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	await machine.remove_ramen()
	#ラーメンをセット
	var ramen = load("res://scenes/ramen/ramen.tscn").instantiate()
	GameState.play_area().set_ramen(ramen)
	
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	EventBus.customer_incoming.emit(cd)
	EventBus.ramen_incoming.emit()
	await get_tree().create_timer(GameSetting.aBeat).timeout
	ramen.find_child("hand").visible = false
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	#await get_tree().create_timer(GameSetting.aBeat).timeout

	await get_tree().create_timer(GameSetting.aBeat).timeout
	await GameState.skill_manager().customer_incoming()
	return
	
	# fever bonus
	#if GameState.stage.is_fever():
		#await ramen.add_score_mult("fever", GameState.stage.get_fever_bonus())
		#await get_tree().create_timer(GameSetting.aBeat*1).timeout
	
func serve_ramen():
	%negi_machine.visible = false
	await GameState.current_ramen.finishing()
			
	%negi_machine.visible = true
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	#GameState.current_ramen.find_child("hand").visible = true	
	GameState.current_ramen.finazile()
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	#await get_tree().create_timer(GameSetting.aBeat*2).timeout
	GameState.current_customer.show_ramen()
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	await GameState.current_customer.eat(3)
	
	#await get_tree().create_timer(GameSetting.aBeat*1).timeout
	#await get_tree().create_timer(GameSetting.aBeat*1).timeout
	InteractionController.set_state(InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE)
	await EventBus.click_somewhere
	InteractionController.set_state(InteractionController.State.IDLE)
	GameState.current_ramen.visible = false
	EventBus.ramen_exit.emit()
	return
		
func scoreing(customer:Customer,ramen:Ramen):
	
	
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
		EventBus.fly_to.emit(customer.tip_sprite(),"cash",GameSetting.aBeat)
		for i in range(2):
			await get_tree().create_timer(GameSetting.aBeat).timeout
		GameState.stage.get_tip(customer.data.tip)
		await GameState.stage.add_fever_lv(customer.data.reward_fever_lv)
		await GameState.skill_manager().customer_happy()

	else:
		await GameState.skill_manager().customer_unhappy()
#
	var customer_result = CustomerResult.new()
	customer_result.is_cleard = is_clear
	customer_result.score = ramen.get_score()
	customer_result.target_score = customer.data.target_score
	customer_result.tip = customer.data.tip
	customer_result.ramen_mult = ramen.score_mult
	customer_result.toppings = []
	for topping in ramen.toppings:
		customer_result.toppings.append([topping.data.topping_id,topping.get_score()])
	
	GameState.stage.remember_result(customer.data,customer_result)
	return customer_result
#func check_clear(score: Dictionary) -> bool:
	#return score.ok

func exit_custmer(customer_result):
	GameState.cleanup_ramen()
	GameState.play_area().cleanup()
	
	if customer_result:
		await EventManager.trigger_before_exit_custmer(GameState.run.stage_idx,customer_result, GameState.current_customer.data)
	
	if not customer_result:
		GameState.cleanup_customer()
	elif not GameState.current_customer.data.protect_for_exit:
		GameState.cleanup_customer()
	#refill_hands()
	
	
	if customer_result:
		await EventManager.trigger_after_exit_custmer(GameState.run.stage_idx,customer_result)
	return
	
func refill_hands():
	var a = GameState.stage.get_num_initial_hand() - GameState.hands().card_num()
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
	await %result_window.pop()
