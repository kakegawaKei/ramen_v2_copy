extends Node2D

var customer_count: int = 0
var cleared: bool = false
#
#@onready var board := $"../PuzzleBoard"
#@onready var ui := $"../UI"

func _ready() -> void:
	# 1) ステージ開始処理
	start_stage()
	# ループ開始（_ready 内で await は避け、deferred 呼び出し）
	call_deferred("_run_stage_loop")

func start_stage() -> void:
	cleared = false
	customer_count = 0
	# ステージ初期化処理
	
	## カードを配る
	#var card_scene = load("res://scenes/ramen/toppoing/topping_card.tscn")
	#for i in 10:
		#var card:ToppingCard = card_scene.instantiate()
		#var data = ToppingData.new()
		#data.colors = ["newness"]
		#data.score = 1
		#card.set_data(data)
		#$kitchen/CardPlace.add_card(card)

	var ramen_scene = load("res://scenes/ramen/ramen.tscn")
	$"/root/Main/kitchen".set_ramen(ramen_scene.instantiate())

func _run_stage_loop() -> void:
	while not cleared:
		customer_count += 1

		# 2) 客来店
		

		# プレイヤーの調理を待つ
		# var solution = await board.solution_submitted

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
	pass
	#ui.show_stage_outro(current_stage, attempt_count)
	# 必要なら次ステージへ
	# current_stage += 1
	# start_stage(current_stage)
	# call_deferred("_run_stage_loop")
