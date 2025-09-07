extends Label

func _ready():
	text = ""

	EventBus.stage_score_updated.connect(_on_stage_score_updated)
	EventBus.cash_update.connect(_on_cash_update)
	#EventBus.stage_initialized.connect(_on_stage_initialized)
	EventBus.stage_start.connect(_on_stage_start)

func _on_stage_score_updated(stage:Stage, key:String, delta):
	if not key in ["fever_lv", "current_score"]:
		return
		
	_upd()
	
func _on_cash_update(delta):
	_upd()
	
func _on_stage_start():
	_upd()
func _upd():
	var stage = GameState.stage
	if stage.is_fever():
		text = "!!! Fever中! スコア x "+ str(stage.get_fever_bonus())
		
		text += "\n"
		
		var a = stage.target_score - stage.current_score
		if a > 0:
			text += "目標スコアまであと " + str(a)
		else:
			text += "目標達成！！" 
	
	else:
		text = "Feverまであと "+ str(stage.fever_lv_th - stage.fever_lv) +"評判ポイント"
		
	text += "\n"
	text += "残り客数 " + str(stage.remaining_customer()) + "人"
	text += "\n"
	text += "cash: "+ str(GameState.run.cash)
