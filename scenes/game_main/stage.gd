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
var hand_limit_bonus = 0
	
func init(stage_id, stage_level):
	target_score = 50
	current_score = 0
	num_customer = 7
	current_customer_idx = 0
	
	
func pop_customer_data() -> CustomerData:
	current_customer_idx += 1
		
	var cd = CustomerData.new()
	if is_fever():
		cd.init_as_fever()
	else:
		cd.init()
	cd.target_score = current_customer_idx +  2
	return cd

func is_finished():
	return num_customer <= current_customer_idx

func add_score(delta:int):
	current_score += delta
	EventBus.stage_score_updated.emit(self, "current_score", delta)

func add_fever_lv(delta:int):
	fever_lv += delta
	EventBus.stage_score_updated.emit(self, "fever_lv", delta)

func is_fever():
	#return true
	return fever_lv >= fever_lv_th

func get_fever_bonus():
	return 0.5

func is_cleared():
	return current_score >= target_score

func get_reward_cash():
	return reward_cash

func get_draw_cost() -> int:
	return 1
	
func can_pay_trash_cost():
	return GameState.run.cash >= get_draw_cost()

func pay_draw_cost():
	GameState.run.add_cash(get_draw_cost() * -1)
	
func remaining_customer():
	return num_customer - current_customer_idx

func add_hand_limit_bonus(d):
	hand_limit_bonus = d
	
func get_num_initial_hand():
	return GameSetting.num_initial_hand + hand_limit_bonus
