extends Node

var rng :RandomNumberGenerator
var  current_customer:Customer
var current_ramen:Ramen:
	get():
		return play_area().ramen

var stage:Stage
var run:Run
var deck:Deck

enum State {ON_STAGE, INTERMISSION,NONE,GAME_OVER,GAME_CLEARED}
var state = State.NONE
#
#func _ready() -> void:

func start_game():	#
	if load_latest_save():
		if run.stage_idx == 1:
			set_state(State.ON_STAGE)
		else:
			set_state(State.INTERMISSION)
	else:
		# run initiaailze
		print_debug("initialize new run")
		init_rnd()
		
		var run = Run.new()
		set_run(run)
		run.init()
		run.timestamp_str = Util.get_timestamp_str()
		SaveLoader.save()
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
	EventBus.customer_exit.emit(current_customer.data)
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
		State.INTERMISSION:"res://scenes/inermission/intermission.tscn",
		State.GAME_OVER:"res://scenes/title/title.tscn",
		State.GAME_CLEARED:"res://scenes/title/title.tscn"
	}
	state = s
	EventManager.cleanup()
	if state in map:
		print_debug(map[state])
		get_tree().change_scene_to_file(map[state])
		if prev_state == State.ON_STAGE and state in [State.INTERMISSION,State.GAME_OVER,State.GAME_CLEARED]:
			SaveLoader.save()
	await get_tree().create_timer(1).timeout
	EventBus.game_state_change.emit(state)

func create_save_data():
	var data = {"data":{},"metadata":{}}
	data["data"]["run"] = run.make_save_data()
	data["data"]["rng_seed"] = str(rng.seed)
	data["data"]["rng_state"] = str(rng.state)
	return data
	
func load_latest_save() -> bool:
	var data = SaveLoader.load_latest_save()
	if not data:
		return false
	
	set_run(Run.new())
	run.load_save_data(data["data"]["run"])
	
	init_rnd(int(data["data"]["rng_seed"]))
	rng.state = int(data["data"]["rng_state"]) 
	print(data["data"]["rng_state"])
	print(rng.state)
	return true
	
func halt_run():
	if not run:
		return
		
	run.is_stopped = true
	SaveLoader.save()
	set_state(State.GAME_OVER)
