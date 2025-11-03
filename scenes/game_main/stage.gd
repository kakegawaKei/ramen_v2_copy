class_name Stage


#var target_score
#var current_score:
	#get():
		#return current_score
	
var num_customer
var current_customer_idx:
	get():
		return num_customer -  customer_data_queue.size() 
var fever_lv = 0
var fever_lv_th = 3

var color_weight = {}	
var hand_limit_bonus = 0
var customer_data_queue:Array[CustomerData] = []

var first_customer_req_score = 5
var req_score_step_delta = 1
var tip = 10

var boss_color = "random"
var boss_score = 12
var boss_tip = 100

var trash_cost = 3
var customer_results:Dictionary[CustomerData,CustomerResult] = {}
var latest_result:CustomerResult = null

var paid_draw_costs = 0
var income = 0
var featured_color
var stage_level


func init(stage_id, stage_level):
	#target_score = 50
	#current_score = 0
	num_customer = 5
	self.stage_level = stage_level
	#current_customer_idx = 0
	
	featured_color = GameState.run.stage_colors[stage_level]
	
	if stage_level == 1:
		num_customer = 3
		
	first_customer_req_score = GameState.run.first_customer_req_score[stage_level-1]
	req_score_step_delta = GameState.run.req_score_step_delta[stage_level-1]
	boss_score = ceili( GameState.run.boss_mult * (first_customer_req_score + req_score_step_delta * (num_customer)))
	if stage_level in GameState.run.yura_days:
		boss_score  = ceili(boss_score * GameState.run.yura_boss_mult)
	tip = (9 + stage_level) * 3
	boss_tip = tip * 3
	#
	#boss_score = 1
	#num_customer = 1
	#first_customer_req_score = 1
	if stage_level == 1 and GameSetting.cheat_skip_first_stage:
		boss_tip = 0 #(num_customer -1) * tip + boss_tip
		boss_score = 1
		num_customer = 1
	if GameSetting.debug_mode and GameSetting.cheat_one_customer_per_stagge:
		num_customer = 1
		
	
	create_customer_data_queue()
	
	
func create_customer_data_queue():
	customer_data_queue = []
	var chara_im_list = {"01":10,"02":30,"03":20}
	#chara_im_list = {"02":30}
	
	var colors = get_customer_colors()
	print_debug("CustomerColors ",colors)
	# normal customer
	for i in num_customer-1:
		
		var cd= CustomerData.new()
		cd.colors = [colors[i]]
		cd.target_score = first_customer_req_score + i * req_score_step_delta
		if i >= 2:
			cd.target_score +=  (i-1) * req_score_step_delta
			
		customer_data_queue.append(cd)
		cd.tip = tip
		var img_idx = Util.random_choice(chara_im_list,GameState.rng)
		if i >= 1:
			if customer_data_queue[i-1].img_idx == img_idx:
				img_idx = Util.random_choice(chara_im_list,GameState.rng)
		cd.img_idx = img_idx
		
		if GameSetting.debug_mode and GameSetting.cheat_all_target_score_is_one:
			cd.target_score = 1
		
		
		if GameSetting.tutorial_active and stage_level == 1:
			cd.is_tutorial = true
			if i == 0:
				cd.colors = ["volume"]
			if i == 1:
				cd.colors = ["newness"]
			if i == 2:
				cd.colors = ["taste"]
	# boss)
	
	var cd= CustomerData.new()
	cd.colors = [colors[num_customer - 1]]
	cd.target_score = boss_score
	cd.tip = boss_tip
	customer_data_queue.append(cd)
	cd.is_boss = true
	if GameSetting.debug_mode and GameSetting.cheat_all_target_score_is_one:
		cd.target_score = 1
	
	if stage_level == 1:
		cd.img_idx = "yura_glass_on"
	elif stage_level in GameState.run.yura_days:
		cd.img_idx = "yura"
		cd.protect_for_exit = true
	else:
		cd.img_idx = Util.random_choice(chara_im_list,GameState.rng)
		
	

func get_customer_colors():
	if featured_color == "all":
		var colors = GameSetting.topping_colors
		var ans = []
		while ans.size() < num_customer:
			ans += Util.shuffle(colors, GameState.rng,5)
		
		return ans
	else: # customer_num = 5に死か対応していない処理のため、拡張時注意
		var cat = GameSetting.topping_colors
		cat.erase(featured_color)
		var c1 = Util.random_choice_array(cat,GameState.rng)
		cat.erase(c1)
		var c2 = cat[0]
		var ans = Util.shuffle([c1,featured_color,featured_color],GameState.rng)
		ans += [c2,featured_color]
		return ans
		
		
		
func pop_customer_data() -> CustomerData:
	#current_customer_idx += 1
		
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
	if customer_data_queue.size() == 0:
		return
		
	await GameState.get_tree().create_timer(GameSetting.aBeat*1).timeout
	for cd in customer_data_queue:
		cd.colors = GameSetting.topping_colors.duplicate()
	EventBus.start_fever.emit()
	for i in range(8):
		await GameState.get_tree().create_timer(GameSetting.aBeat).timeout
		
	
	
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
			return customer_results[c].is_cleard
			
	return false

func get_latest_customer_result()->CustomerResult:
	return latest_result
	
func remember_result(cd:CustomerData,customer_result:CustomerResult):
	customer_results[cd] = customer_result
	latest_result = customer_result
	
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

func num_served_customer():
	return customer_results.size()
