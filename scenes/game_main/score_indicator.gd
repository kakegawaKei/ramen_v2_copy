extends Node2D

func _ready():
	EventBus.stage_score_updated.connect(_on_stage_score_updated)
	EventBus.stage_initialized.connect(_on_stage_initialized)
	EventBus.stage_initialized.connect(_on_stage_initialized)
	call_deferred("draw")
	
func _on_stage_score_updated(stage:Stage, key:String, delta):
	print_debug("_on_stage_score_updated", key)
	
	draw()

func _on_stage_initialized():
	draw()
	
func draw():
	var stage = GameState.stage
	
	if not stage:
		return
		
	var scores = [
		#"current_score",
		#		"target_score", 
				"current_customer_idx", 
				"num_customer", 
				"fever_lv",
				"fever_lv_th", ]
				
	var text = ""
	for s  in  scores:
		var v = stage.get(s)
		text += s + ":  "  + str(int(v)) + "\n"
	
	$CurrentScore.text = text
		
