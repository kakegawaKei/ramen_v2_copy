extends Label

var orig 
var _cash
var cash:
	set(x):
		text = orig.replace("{x}",str(x))
		_cash = x
	get():
		return _cash
func _ready():

	EventBus.cash_update.connect(_on_cash_update)
	#EventBus.stage_initialized.connect(_on_stage_initialized)
	call_deferred("init")	
	orig = text
func init():
	cash =  GameState.run.cash
	
func _on_cash_update(a):
	var tween = create_tween()
	tween.tween_property(self, "cash", GameState.run.cash, GameSetting.aBeat)
