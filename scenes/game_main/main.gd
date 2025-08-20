extends Node2D

var customer_count: int = 0
var cleared: bool = false
#
#@onready var board := $"../PuzzleBoard"
#@onready var ui := $"../UI"
var Cards_Selecteds

func _ready() -> void:
	# 1) ステージ開始処理
	Cards_Selecteds = $/root/Main/kitchen/SelectedCards
	# ループ開始（_ready 内で await は避け、deferred 呼び出し）
	call_deferred("_run_stage_loop")

func start_stage() -> void:
	cleared = false
	customer_count = 0
	# ステージ初期化処理
	var stage = Stage.new()
	stage.init("stage_id", "stage_lv")
	GameState.set_stage(stage)
	
func pop_cusstomer():
	
	#客来店
	var customer_card = load("res://scenes/card/customer_card.tscn").instantiate()
	var cd = GameState.stage.pop_customer_data()
	customer_card.set_data(cd)
	Cards_Selecteds.add_card(customer_card)
	
	var customer = load("res://scenes/customer/customer.tscn").instantiate()
	customer.set_data(cd)
	$"/root/Main/CustomerLocation".add_child(customer)
	GameState.new_customer(customer)
	
	#ラーメンをセット
	var ramen = load("res://scenes/ramen/ramen.tscn").instantiate()
	$"/root/Main/kitchen".set_ramen(ramen)
	GameState.new_ramen(ramen)

	
func _run_stage_loop() -> void:
	start_stage()
	while not cleared:
		customer_count += 1

		await pop_cusstomer()
		
		#調理開始を待つ
		await EventBus.state__start_cooking
		#調理演出の終了を待つ
		
		# 3) 評価
		#var score := 
		await scoreing(GameState.current_customer, GameState.current_ramen)
		#ui.show_evaluation(score)

		# 4) クリア判定
		#cleared = check_clear(score)

		# 5) ステージ終了処理
		exit_custmer()
		
		if GameState.stage.is_finished():
			await get_tree().create_timer(1).timeout
			break
	end_stage()

func scoreing(customer:Customer,ramen:Ramen):
	
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	for card in ramen.cards:
		ramen.apply_topping(card)
		await card.consume(ramen.get_score_of(card))
		
	GameState.stage.add_score(ramen.get_score())
	
	var is_clear = ramen.get_score() >= customer.data.target_score
		
	await customer.react(is_clear)
	
	if is_clear:
		GameState.stage.add_fever_lv(customer.data.reward_fever_lv)
		

func check_clear(score: Dictionary) -> bool:
	return score.ok

func exit_custmer():
	Cards_Selecteds.cleanup()
	GameState.cleanup_customer()
	GameState.cleanup_ramen()
	
func end_stage() -> void:
	pass
