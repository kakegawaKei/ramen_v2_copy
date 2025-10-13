extends Node

var rng :RandomNumberGenerator
var  current_customer:Customer
var current_ramen:Ramen:
	get():
		return play_area().ramen

var stage:Stage
var run:Run
var deck:Deck

enum State {ON_STAGE, INTERMISSION}
var state = State.ON_STAGE

func _ready() -> void:
	init_rnd(100)
	
	var run = Run.new()
	set_run(run)
	run.init()
	
func init_rnd(seed):
	rng = RandomNumberGenerator.new()
	#rng.seed = seed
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
