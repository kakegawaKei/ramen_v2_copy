extends Node2D

func _ready():
	EventBus.connect("kitchen__update_ramen", _on_kitchen__update_ramen)
	EventBus.connect("customer_incoming", _on_customer_incoming)
	

func _on_kitchen__update_ramen(ramen:Ramen):
	draw_score(ramen)
	pass
	
var effect_icons:Dictionary[ToppingEffect, EffectIcon] = {}

func draw_score(ramen:Ramen):
	var text = ""
	text = str(ramen.get_base_score())
	text +=  "x " + str(int(ramen.score_mult*100)) + "%"
	text += " = " + str(ramen.get_score())
	$Score.text = text

	$ColorIcon.colors = GameState.play_area().get_next_color()
	
	$ToppingLimit.text = tr("num_addable_topping") + ":"  + str( GameState.play_area().num_playable_topping())

	for effect in GameState.play_area().stocked_effects:
		#if  effect.duration == 0:
			#break
		if effect in effect_icons:
			effect_icons[effect].effect = effect
		else:
			var icon  = load("res://scenes/card/effect_icon.tscn").instantiate()
			$efs.add_child(icon)
			effect_icons[effect] = icon
			effect_icons[effect].effect = effect
			print(icon)

func _on_customer_incoming(cd):
	$Score.text = ""
	$ColorIcon.colors = []
	$ToppingLimit.text = ""
	for e in effect_icons:
		$efs.remove_child(effect_icons[e])
		effect_icons[e].queue_free()
		
	effect_icons = {}
