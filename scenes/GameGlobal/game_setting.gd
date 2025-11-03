extends Node

var _topping_colors:Array[String] = ["newness", "volume", "taste"]
var topping_colors:
	get():
		return _topping_colors.duplicate()
var _aBeat = 60.0/128.0
var beat_mult = 1.0
var aBeat:
	get():
		if beat_mult <= 0:
			return 0
		else:
			return _aBeat / beat_mult

var wilid_card_effect_ids = ["ef_wild"]

var skill_price = 60

var card_width = 160
var card_height = 280

var num_initial_hand = 7

var num_max_topping = 6

var effect_duration = aBeat

var world_heigh = 1080
var world_width = 1920

var img_idx_yura_glass_on = "yura_glass_on"
var img_idx_yura = "yura"

var _first_customer_req_score = [4,5,9,16,27,42,55,70,85,100]
var _first_customer_req_score_modifier = [1,1,2,3,4,4,5,6,7,8]
var first_customer_req_score:
	get():
		var result = _first_customer_req_score.duplicate()
		for i in range(result.size()):
			result[i] += _first_customer_req_score_modifier[i] * normal_costomer_modifier
		return result
		
var normal_costomer_modifier = 0
var normal_costomer_modifier_default = 0
var req_score_step_delta = [1,1,2,2,3,3,4,5,7,9]

var yura_boss_mult = 1.3
var yura_boss_mult_default = 1.3

var boss_mult = 1.5
var boss_mult_default = 1.5

var initial_cash = 30
var initial_cash_default = 30


var tutorior_card_set = ["t_tamago","t_icecream","t_aona","t_atuage"]
var tutorior_card_set_2 = ["t_icecream","t_sheet","t_aona","t_atuage","t_atuage","t_tamago","t_tamago"]
var tutorior_card_set_3 = ["t_big_mennma","t_buta1","t_banana","t_buta1"]
var colors = {
	"newness":Color(60/256.0, 202/256.0, 216/256.0),
	"taste":Color(179/256.0, 216/256.0, 60/256.0),
	"volume":Color(245/256.0, 85/256.0, 62/256.0),
	"normal":Color(255/256.0, 168/256.0, 58/256.0),
	"boosted":Color(231/256.0, 92/256.0, 231/256.0),
}
#
#var cheat_all_cards_are_wild = true
#var cheat_fixed_initial_hand_card = []# ["t_big_mennma"]#["t_buta1","t_buta1","t_mabo"]
#var cheat_play_card_limit_is_max = true
#var cheat_initial_skill = ["s_trash_and_bonus"]
#var cheat_skip_first_stage = false
#var cheat_always_fever = true


var tutorial_active = true

var debug_mode  = false
var cheat_all_cards_are_wild = false
var cheat_fixed_initial_hand_card = []#["t_icecream","t_icecream","t_icecream","t_icecream","t_icecream","t_icecream","t_icecream"]
var cheat_play_card_limit_is_max = false
var cheat_initial_skill = {} #= {"s_resonance":1}#{"s_unhappy_recovery":1}#{"s_trash_and_bonus":4}#["s_noreturn_2","s_good_stuff"]
var cheat_skip_first_stage = false
var cheat_always_fever = false
var cheat_all_target_score_is_one = false
var cheat_one_customer_per_stagge = false
var cheat_all_event_off = false


static var dir_path := ProjectSettings.globalize_path("user://game_setting")
static var file_name = "setting.json"
static func _join(dir_path: String, fname: String) -> String:
	if dir_path.ends_with("/") or dir_path.ends_with("\\"):
		return dir_path + fname
	return dir_path + "/" + fname
	
func _ready() -> void:
	load_data()
	
func save():

	# データ整形
	var path = _join(dir_path, file_name)
		
	if not DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_recursive_absolute(dir_path)
		
	var data = {}
	data["normal_costomer_modifier"] = normal_costomer_modifier
	data["boss_mult"] = boss_mult
	data["yura_boss_mult"] = yura_boss_mult
	data["initial_cash"] = initial_cash
	
	# 書き出し
	var json_text := JSON.stringify(data, "  ")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Failed to open file for write: %s (err=%d)" % [path, FileAccess.get_open_error()])
		return
	f.store_string(json_text)
	f.close()
	print_debug("Saved:", path)

func load_data():
	var path = _join(dir_path, file_name)
	if not FileAccess.file_exists(path):
		return
		
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	normal_costomer_modifier = data["normal_costomer_modifier"]
	boss_mult = data["boss_mult"]
	yura_boss_mult = data["yura_boss_mult"]
	initial_cash = data["initial_cash"]
	
