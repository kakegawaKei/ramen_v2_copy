class_name Stage


var target_score
var current_score:
	get():
		return current_score
	
var num_customer
var current_customer_idx
var fever_lv = 0
var fever_lv_th = 5

func init(stage_id, stage_level):
	target_score = 50
	current_score = 0
	num_customer = 10
	current_customer_idx = 0
	
func pop_customer_data() -> CustomerData:
	current_customer_idx += 1
		
	var cd = CustomerData.new()
	cd.init()
	return cd

func is_finished():
	return num_customer <= current_customer_idx

func add_score(delta):
	current_score += delta
	EventBus.stage_score_updated.emit(self, "current_score", delta)

func add_fever_lv(delta):
	fever_lv += delta
	EventBus.stage_score_updated.emit(self, "fever_lv", delta)
