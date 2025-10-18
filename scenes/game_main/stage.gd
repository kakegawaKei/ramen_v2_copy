class_name Stage


#var target_score
#var current_score:
	#get():
		#return current_score
	
var num_customer
var current_customer_idx:
	get():
		return num_customer -  customer_data_queue.size() - 1
var fever_lv = 0
var fever_lv_th = 3

var color_weight = {}	
var hand_limit_bonus = 0
var customer_data_queue:Array[CustomerData] = []

var first_customer_req_score = 5
var req_score_step_delta = 1
var req_score_step_span = 1
var tip = 10

var boss_color = "random"
var boss_score = 12
var boss_tip = 100

var trash_cost = 3
var customer_results = {}
var latest_result = "EMPTY"

var paid_draw_costs = 0
var income = 0

func init(stage_id, stage_level):
	#target_score = 50
	#current_score = 0
	num_customer = 5
	#current_customer_idx = 0
	
	
	color_weight = {"newness":2, "volume":2, "taste":2}
	
	var mult_a = 1.45
	var mult_b = 1.3
	var mult_c = 1.4
	first_customer_req_score = ceili(5*pow(mult_a,stage_level-1))
	req_score_step_delta = ceili(1*pow(mult_b,stage_level-1))
	boss_score = ceili(12*pow(mult_c,stage_level-1))
	if stage_level % 3 == 0:
		boss_score  = ceili(boss_score * 1.3)
	tip = (9 + stage_level) * 3
	boss_tip = tip * 3
	#
	#boss_score = 1
	#num_customer = 1
	#first_customer_req_score = 1
	if stage_level == 1 and GameSetting.cheat_skip_first_stage:
		boss_tip = (num_customer -1) * tip + boss_tip
		boss_score = 1
		num_customer = 1
	
	create_customer_data_queue()
	
func create_customer_data_queue():
	var color_array = []
	
	var color_catalogue = []
	
	# normal customer
	for i in num_customer-1:
		if color_catalogue.size() == 0:
			for c in color_weight:
				for n in color_weight[c]:
					color_catalogue.append(c)
		
		var cd= CustomerData.new()
		var idx = GameState.rng.randi_range(0,color_catalogue.size()-1)
		cd.colors = [color_catalogue.pop_at(idx)]
		cd.target_score = first_customer_req_score + floori(float(i) / req_score_step_span) * req_score_step_delta
		customer_data_queue.append(cd)
		cd.tip = tip
		
	# boss)
	
	var cd= CustomerData.new()
	if boss_color == "random":
		cd.colors = [Util.random_choice(color_weight,GameState.rng)]
	else:
		cd.colors = [boss_color]
	cd.target_score = boss_score
	cd.tip = boss_tip
	customer_data_queue.append(cd)
	cd.is_boss = true
	

func pop_customer_data() -> CustomerData:
	current_customer_idx += 1
		
	var cd = customer_data_queue.pop_front()
	return cd

func is_finished():
	return customer_data_queue.size() == 0

#func add_score(delta:int):
	##current_score += delta
	#EventBus.stage_score_updated.emit(self, "current_score", delta)

func add_fever_lv(delta:int):
	var prev_fv = is_fever() 
	fever_lv += delta
	EventBus.stage_score_updated.emit(self, "fever_lv", delta)
	
	if is_fever() and not prev_fv:	
		await start_fever()
		
func start_fever():
	await GameState.get_tree().create_timer(GameSetting.aBeat*1).timeout
	for cd in customer_data_queue:
		cd.colors = GameSetting.topping_colors.duplicate()
	EventBus.start_fever.emit()
	await GameState.get_tree().create_timer(GameSetting.aBeat*8).timeout
	
func is_fever():
	#return true
	if GameSetting.cheat_always_fever:
		return true
	return fever_lv >= fever_lv_th
#
#func get_fever_bonus():
	#return 0.5

func is_cleared():
	for c in customer_results:
		if c.is_boss:
			return customer_results[c]
			
	return false

func get_latest_customer_result():
	latest_result
	
func remember_result(cd:CustomerData,is_cleared):
	customer_results[cd] = is_cleared
	latest_result = is_cleared
	
func get_draw_cost() -> int:
	return trash_cost
	
func can_pay_trash_cost():
	return GameState.run.cash >= get_draw_cost()

func pay_draw_cost():
	var fee = get_draw_cost()
	GameState.run.add_cash(fee * -1)
	paid_draw_costs += fee
	trash_cost += 1
	
	
func remaining_customer():
	return customer_data_queue.size()

func add_hand_limit(d):
	hand_limit_bonus = d
	
func get_num_initial_hand():
	return GameSetting.num_initial_hand + hand_limit_bonus

func get_tip(tip):
	GameState.run.add_cash(tip)
	income += tip
