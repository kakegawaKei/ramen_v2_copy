class_name Customer
extends Node2D

var data:CustomerData


func set_data(d):
	data = d

func react(is_good):
	if is_good:
		$eval/smile.visible = true
	else:
		$eval/sad.visible = true
		
	var v = $eval.position + Vector2(0,-100)
	var tween = create_tween()
	tween.tween_property($eval,"position",v,GameSetting.aBeat*2)

	await get_tree().create_timer(GameSetting.aBeat*2).timeout
