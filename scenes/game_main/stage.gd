class_name Stage


var target_score
var current_score:
	get():
		return current_score
	
var num_customer
var current_customer_idx
var fever_lv = 0
var fever_lv_th = 4
var reward_cash = 100

var color_weight = {}	
var hand_limit_bonus = 0
var customer_data_queue:Array[CustomerData] = []

var first_customer_req_score = 5
var req_score_step_delta = 1
var req_score_step_span = 2
var tip = 10

var boss_color = "random"
var boss_score = 12
var boss_tip = 100

var trash_cost = 3

func init(stage_id, stage_level):
	target_score = 50
	current_score = 0
	num_customer = 7
	current_customer_idx = 0
	
	
	color_weight = {"newness":2, "volume":2, "taste":2}
	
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
	return num_customer <= current_customer_idx

func add_score(delta:int):
	current_score += delta
	EventBus.stage_score_updated.emit(self, "current_score", delta)

func add_fever_lv(delta:int):
	var prev_fv = is_fever() 
	fever_lv += delta
	EventBus.stage_score_updated.emit(self, "fever_lv", delta)
	
	if is_fever() and not prev_fv:	
		for cd in customer_data_queue:
			cd.colors = GameSetting.topping_colors.duplicate()

func is_fever():
	#return true
	return fever_lv >= fever_lv_th
#
#func get_fever_bonus():
	#return 0.5

func is_cleared():
	return current_score >= target_score

func get_reward_cash():
	return reward_cash

func get_draw_cost() -> int:
	return trash_cost
	
func can_pay_trash_cost():
	return GameState.run.cash >= get_draw_cost()

func pay_draw_cost():
	GameState.run.add_cash(get_draw_cost() * -1)
	trash_cost += 1
	
func remaining_customer():
	return customer_data_queue.size()

func add_hand_limit_bonus(d):
	hand_limit_bonus = d
	
func get_num_initial_hand():
	return GameSetting.num_initial_hand + hand_limit_bonus
