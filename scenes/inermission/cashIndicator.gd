extends Label

func _ready():
	text = ""

	EventBus.cash_update.connect(_on_cash_update)
	#EventBus.stage_initialized.connect(_on_stage_initialized)
	call_deferred("init")	
func init():
	_on_cash_update(0)
	
func _on_cash_update(a):
	text = "stage_no = " + str(GameState.run.stage_idx)
	text = "cash: "+ str(GameState.run.cash)
