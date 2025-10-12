extends RefCounted
class_name StageSavePoint
	
var saved_cards = []

var saved_skills = []
var saved_cash = 0
var saved_customer_data_queue
var rng_state
var deck_card_idx
var trash_cost
var customer_results

var stage_paid_draw_costs
var stage_income

func make():
	saved_customer_data_queue = GameState.stage.customer_data_queue.duplicate()
	trash_cost = GameState.stage.trash_cost
	customer_results = GameState.stage.customer_results
	
	
	saved_cards = []
	for c in GameState.hands().cards:
		saved_cards.append(c.my_copy())
	
	saved_skills = []
	for skill in GameState.skill_manager().skills:
		saved_skills.append(skill.my_copy())
		
	saved_cash = GameState.run.cash
	rng_state = GameState.rng.state
	
	deck_card_idx = GameState.deck.idx
	
	stage_paid_draw_costs = GameState.stage.paid_draw_costs
	stage_income = GameState.stage.income
	
func back_to_point():
	GameState.stage.customer_data_queue = saved_customer_data_queue
	GameState.stage.trash_cost = trash_cost
	GameState.stage.customer_results = customer_results
	saved_customer_data_queue = []
	
	var _cards = GameState.hands().cards.duplicate()
	for c in _cards:
		GameState.hands().remove_card(c)
	for c in saved_cards:
		GameState.hands().add_card(c,Vector2(0,0),true)
	saved_cards = []
	
	
	var _skills = GameState.skill_manager().skills.duplicate()
	for s in _skills:
		GameState.skill_manager().remove_skill(s)
	for s in saved_skills:
		GameState.skill_manager().add_skill(s)
	saved_skills = []

	var delta=saved_cash-GameState.run.cash
	GameState.run.add_cash(delta)
	
	GameState.rng.state = rng_state
	GameState.deck.idx = deck_card_idx
	
	GameState.stage.paid_draw_costs = stage_paid_draw_costs
	GameState.stage.income = stage_income
