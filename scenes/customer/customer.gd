class_name Customer
extends Node2D

var data:CustomerData

func set_data(d):
	data = d
	create_img()

func react(is_good):
	if is_good:
		$eval/smile.visible = true
	else:
		$eval/sad.visible = true
		
	var v = $eval.position + Vector2(0,-100)
	var tween = create_tween()
	tween.tween_property($eval,"position",v,GameSetting.aBeat*2)

	await get_tree().create_timer(GameSetting.aBeat*2).timeout

func create_img():
	var list = {"01":10,"02":10}
	
	var img_idx = Util.random_choice(list,GameState.rng)
	
	var chara = load("res://scenes/customer/img/"+img_idx+".tscn").instantiate()
	
	var randomaize_list = {"01":{"a":3,"b":3}, "02":{"a":3,"b":3}}
	
	for r in randomaize_list[img_idx]:
		for c in chara.find_child(r).get_children():
			c.visible = false
		var x = Util.random_choice_array(Array(range(1,randomaize_list[img_idx][r]+1)),GameState.rng)
		chara.find_child(r).find_child(str(x)).visible = true
	
	add_child(chara)

func show_ramen():
	if $chara/ramen:
		$chara/ramen.visible = true
	if $chara/ramen_tmp:
		$chara/ramen_tmp.visible = true
	
func eat():
	if $chara/ramen_tmp:
		$chara/ramen_tmp.visible = false
	show_element("Larm","2")
	show_element("Rarm","2")
	for i in range(3):
		show_element("Rarm","3")
		$chara/mouth.visible = true
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		show_element("Rarm","2")
		$chara/mouth.visible = false
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
	
func show_element(x1,x2):
	var tgt = $chara.find_child(x1).find_child(x2)
	
	if not tgt:
		return
	
	for c in $chara.find_child(x1).get_children():
		c.visible = false
	tgt.visible = true
