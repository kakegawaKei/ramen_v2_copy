extends Node

var rng :RandomNumberGenerator
var  current_customer:Customer
var current_ramen:Ramen:
	get():
		return play_area().ramen

var stage:Stage
var run:Run
var deck:Deck

enum State {ON_STAGE, INTERMISSION,NONE}
var state = State.NONE
#
#func _ready() -> void:

func start_game():	#
	if load_latest_save():
		set_state(State.INTERMISSION)
	else:
		# run initiaailze
		print_debug("initialize new run")
		init_rnd()
		
		var run = Run.new()
		set_run(run)
		run.init()
		set_state(State.ON_STAGE)
	
func init_rnd(seed=null):
	rng = RandomNumberGenerator.new()
	if not seed:
		rng.seed = Time.get_unix_time_from_system()
	else:
		rng.seed = seed
	# stateを保存する

func new_customer(cd:Customer):
	current_customer = cd
	

func cleanup_customer():
	EventBus.customer_incoming.emit(current_customer.data)
	current_customer.free()
	current_customer = null
	
func cleanup_ramen():
	current_ramen.free()
	current_ramen = null

func set_stage(s):
	stage = s

func set_run(r):
	run = r
	
func set_deck(d):
	deck = d

func play_area()->PlayArea:
	return $/root/Main/kitchen/PlayArea

func hands()->CardPlace:
	return $/root/Main/kitchen/CardPlace

func skill_manager()->SkillManager:
	match state:
		State.ON_STAGE:
			return $/root/Main/SkillManager
		State.INTERMISSION:
			return $/root/Intermission/shop_windows/Status/SkillUpdateList
	return null

func set_state(s:State):
	var prev_state = state
	if state == s:
		return
	var map = {
		State.ON_STAGE:"res://scenes/game_main/main.tscn",
		State.INTERMISSION:"res://scenes/inermission/intermission.tscn"
	}
		
	state = s
	if state in map:
		print_debug(map[state])
		get_tree().change_scene_to_file(map[state])
		if state == State.INTERMISSION and prev_state == State.ON_STAGE:
			save()
	await get_tree().create_timer(1).timeout
	EventBus.game_state_change.emit(state)


func save():
	var data = {"data":{},"metadata":{}}
	data["data"]["run"] = run.make_save_data()
	data["data"]["rng_seed"] = rng.seed
	data["data"]["rng_state"] = rng.state
	
	# タイムスタンプ生成（ゼロ埋め）
	var dt := Time.get_datetime_dict_from_system()
	var stamp := "%04d%02d%02d%02d%02d%02d" % [dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second]
	var path := "res://savedata/savedata_%s.json" % stamp

	# JSON化（整形したくなければ第二引数を "" に）
	var json_text := JSON.stringify(data, "  ")

	# 書き出し
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Failed to open file for write: %s (err=%d)" % [path, FileAccess.get_open_error()])
		return
	f.store_string(json_text)
	f.close()
	print_debug("Saved:", path)
	
func load_latest_save() -> bool:
	var path := "res://savedata/"
	var data = SaveLoader.load_latest_save(path)
	if not data:
		return false
	
	set_run(Run.new())
	run.load_save_data(data["data"]["run"])
	
	init_rnd(data["data"]["rng_seed"])
	rng.state = data["data"]["rng_state"] 
	
	return true
	
