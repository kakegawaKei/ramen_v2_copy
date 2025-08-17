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
	
	#客来店
	var customer_card = load("res://scenes/card/customer_card.tscn").instantiate()
	var cd = CustomerData.new()
	cd.init()
	customer_card.set_data(cd)
	Cards_Selecteds.add_card(customer_card)
	
	var customer = load("res://scenes/customer/customer.tscn").instantiate()
	customer.set_data(cd)
	$"/root/Main/".add_child(customer)
	GameState.new_customer(customer)
	
	#ラーメンをセット
	var ramen = load("res://scenes/ramen/ramen.tscn").instantiate()
	$"/root/Main/kitchen".set_ramen(ramen)
	GameState.new_ramen(ramen)

	
func _run_stage_loop() -> void:
	while not cleared:
		customer_count += 1

		await start_stage()
		
		#調理開始を待つ
		await EventBus.state__start_cooking
		#調理演出の終了を待つ
		
		# 3) 評価
		#var score := evaluate(problem, solution)
		#ui.show_evaluation(score)

		# 4) クリア判定
		#cleared = check_clear(score)
		if not cleared:
			#ui.show_try_again()
			# UIの「次の問題へ」押下を待つ（または数秒待つでもOK）
			await get_tree().create_timer(1).timeout
			

		# 5) ステージ終了処理
		end_stage()

func evaluate(problem, solution) -> Dictionary:
	# --- ここをゲーム固有の採点に置き換える ---
	#var ok := (problem == solution)   # ダミー判定
	#return {"ok": ok, "detail": {}}
	return {}

func check_clear(score: Dictionary) -> bool:
	return score.ok

func end_stage() -> void:
	Cards_Selecteds.cleanup()
	GameState.cleanup_customer()
	GameState.cleanup_ramen()
