extends Label

func _ready():
	text = ""

	EventBus.stage_score_updated.connect(_on_stage_score_updated)
	EventBus.cash_update.connect(_on_cash_update)
	#EventBus.stage_initialized.connect(_on_stage_initialized)
	EventBus.stage_start.connect(_on_stage_start)

	EventBus.customer_incoming.connect(_on_customer_incoming)

func _on_stage_score_updated(stage:Stage, key:String, delta):
	if not key in ["fever_lv", "current_score"]:
		return
		
	_upd()
	
func _on_cash_update(delta):
	_upd()
	
func _on_customer_incoming(cd:CustomerData):
	_upd()
	
func _on_stage_start():
	_upd()
func _upd():
	var stage = GameState.stage
	text = "stage_no = " + str(GameState.run.stage_idx) + "\n"
	if stage.is_fever():
		text += "!!! Fever中!"#+ str(stage.get_fever_bonus())
		
		text += "\n"
		#
		#var a = stage.target_score - stage.current_score
		#if a > 0:
			#text += "目標スコアまであと " + str(a)
		#else:
			#text += "目標達成！！" 
	
	else:
		text += "Feverまであと "+ str(stage.fever_lv_th - stage.fever_lv) +"評判ポイント"
		
	text += "\n"
	text += "残り客数 " + str(stage.remaining_customer()+1) + "人"
	text += "\n"
	text += "cash: "+ str(GameState.run.cash)
	text += "\n"
	text += "返品コスト:" + str(GameState.stage.get_draw_cost())
	text += "\n"
	for i in min(2,GameState.stage.customer_data_queue.size()):
		text += "\n"
		
		if stage.customer_data_queue[i].is_boss:
			text += "最後の客："		
		else:
			text += "次の客："
			
		for c in GameState.stage.customer_data_queue[i].colors:
			text += c + ","
	
	
