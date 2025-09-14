extends Node2D

func _ready():
	EventBus.connect("kitchen__update_ramen", _on_kitchen__update_ramen)
	

func _on_kitchen__update_ramen(ramen:Ramen):
	draw_score(ramen)
	pass
	

func draw_score(ramen:Ramen):
	var text = ""
	text = str(ramen.get_base_score())
	text +=  "x " + str(int(ramen.score_mult*100)) + "%"
	text += " = " + str(ramen.get_score())
	$Score.text = text

	$ColorIcon.colors = GameState.play_area().get_next_color()
	
