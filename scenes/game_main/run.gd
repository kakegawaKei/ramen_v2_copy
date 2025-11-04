class_name Run


var timestamp_str
var cash:int = 0
var pack_list:Array[ToppingPack] = []
var skill_id_list = {}
var stage_idx:int = 1
var last_stage_idx = 4
var stage_colors = {}
var yura_days = [4,7,10]
var is_stopped = false
var is_game_over = false
var is_cleared = false

var latest_stage_result

var first_customer_req_score
var yura_boss_mult
var boss_mult
var req_score_step_delta
var initial_cash

var event_flag = {}

func init():
	
	for id in ["p_newness_1","p_taste_1","p_volume_1","p_balance_common","p_balance_common"]:
		pack_list.append(Loader.pack_loader.create_topping_pack(id))
	if GameSetting.cheat_initial_skill.size() > 0:
		skill_id_list= GameSetting.cheat_initial_skill
	#skill_id_list["s_dummy_cqc"] = 10
	#skill_id_list["s_dummy_marksman"] = 10
	#skill_id_list["s_dummy_focus"] = 10
	
	for i in range(1, last_stage_idx+1):
		if i <= 1:
			stage_colors[i] = "all"
		else:
			stage_colors[i] = Util.random_choice_array(GameSetting.topping_colors+GameSetting.topping_colors+GameSetting.topping_colors + ["all"])
			
	first_customer_req_score = GameSetting.first_customer_req_score
	yura_boss_mult = GameSetting.yura_boss_mult
	boss_mult = GameSetting.boss_mult
	req_score_step_delta = GameSetting.req_score_step_delta
	initial_cash = GameSetting.initial_cash
		
	cash = initial_cash

func load_save_data(data):
	timestamp_str = data["timestamp_str"]
	cash = data["cash"]
	stage_idx = data["stage_idx"]
	skill_id_list = data["skill_id_list"]
	pack_list = []
	for id in data["pack_id_list"]:
		pack_list.append(Loader.pack_loader.create_topping_pack(id))
		
	stage_colors = {}
	for key in  data["stage_colors"]:
		stage_colors[int(key)] = data["stage_colors"][key]
	
	first_customer_req_score = _fetch(data,"first_customer_req_score",GameSetting.first_customer_req_score)
	yura_boss_mult = _fetch(data,"yura_boss_mult",GameSetting.yura_boss_mult)
	boss_mult = _fetch(data,"boss_mult",GameSetting.boss_mult)
	initial_cash = _fetch(data,"initial_cash",GameSetting.initial_cash)
	req_score_step_delta = _fetch(data,"req_score_step_delta",GameSetting.req_score_step_delta)
	
	event_flag = _fetch(data,"event_flag",{})
		
func _fetch(data,key,default):
	if key in data:
		return data[key]
	return default
func make_save_data():
	var data = {}
	data["cash"] = cash
	data["stage_idx"] = stage_idx
	data["skill_id_list"] = skill_id_list
	var pack_id_list = []
	for p in pack_list:
		pack_id_list.append(p.pack_id)
	data["pack_id_list"] = pack_id_list
	data["stage_colors"] = stage_colors
	data["timestamp_str"] = timestamp_str
	
	data["first_customer_req_score"] = first_customer_req_score
	data["yura_boss_mult"] = yura_boss_mult
	data["boss_mult"] = boss_mult
	data["req_score_step_delta"] = req_score_step_delta
	data["initial_cash"] = initial_cash
	data["event_flag"] = event_flag
	
	return data

func add_cash(v):
	cash += v
	EventBus.cash_update.emit(v)
			

func make_deck_card_list() -> Array[String]:
	var res:Array[String] = []
	for p in pack_list:
		
		res.append_array(p.get_topping_ids())
	return res

func get_num_play():
	return 3

func replace_pack(new_pack, old_pack,new_pack_idx=-1):
	var idx = 0
	for p in  pack_list:
		if p.pack_id == old_pack.pack_id:
			break
		idx += 1
	if idx >= pack_list.size():
		push_error("no such pack in deck,", old_pack.pack_id)
		return
	pack_list.pop_at(idx)
	pack_list.insert(new_pack_idx,new_pack)

func add_skill(skill_id,initial_lv = 1):
	skill_id_list[skill_id] = initial_lv
	EventBus.skill_added.emit(skill_id)
	
func skill_addable(skill_id):
	if skill_id in skill_id_list:
		return false
	if skill_id_list.size() >=  get_max_skill_num():
		return false
	return true

	
	

func remove_skill(skill_id):
	skill_id_list.erase(skill_id)
	EventBus.skill_removed.emit(skill_id)

func update_skill(skill_id):
	skill_id_list[skill_id] +=  1
	print_debug("skill_updated ", skill_id)
	EventBus.skill_updated.emit(skill_id)
	
func get_skill_update_fee(skill_id) -> int:
	return (skill_id_list[skill_id]+1) * GameSetting.skill_price
	
func get_max_skill_num():
	return 6

func pick_pack_for_shop(n):
	var packs = Loader.pack_loader.get_pack_catalogue()
	var list = {}
	for pack in packs:
		var w = pack.get_weight(stage_idx)
		if w > 0:
			list[pack] = w
		
	var ans = []
	var prev_color = ""
	for i in n:
		#print(GameState.rng.seed, " ",GameState.rng.state)
		var choosen = Util.random_choice(list,GameState.rng)
		if choosen.colors[0] == prev_color:
			choosen = Util.random_choice(list,GameState.rng)
		prev_color = choosen.colors[0]
		ans.append(choosen.pack_id)
		list.erase(choosen)
	return ans

func pick_skill_for_shop(n):
	var list = {}
	for skill_id in Loader.skill_loader.data_table:
		if skill_id in skill_id_list or  Loader.skill_loader.is_not_for_sale(skill_id):
			continue
		list[skill_id] = 10
			
		
	var ans = []
	for i in n:
		if list.size() == 0:
			break
		var choosen
		#
		#if stage_idx == 2 and i == 0:
			#var special_list = {}
			#special_list["s_good_stuff"] = 1
			#special_list["s_boost_low_rality"] = 1
			#special_list["s_firstlook"] = 1
			#choosen = Util.random_choice(special_list,GameState.rng)
		#else:
		choosen = Util.random_choice(list,GameState.rng)
		ans.append(choosen)
		list.erase(choosen)
	return ans

func inc_stage():
	stage_idx += 1
	

func remain_date_for_yura():
	var tgt = 0
	for d in yura_days:
		if d >= stage_idx:
			tgt = d
			break
	return tgt - stage_idx
	
func get_next_yura_day():
	for d in yura_days:
		if d >= stage_idx:
			return d
	
func is_last_stage():
	return stage_idx == last_stage_idx

func check_event_flag(key):
	if not key in event_flag:
		return 0
	else:
		return event_flag[key]
