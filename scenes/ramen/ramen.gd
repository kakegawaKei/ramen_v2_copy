class_name Ramen
extends Node2D
#
#var toppings:Array[ToppingData]:
	#get():
		#var res:Array[ToppingData] = []
		#for c in cards:
			#res.append(c.data)
		#return res
#var topping_multiplaiers:Dictionary[ToppingCard, float] = {} 

#var cards:Array[ToppingCard] = []
var toppings:Array[ToppingCard] = []

var _topping_limit = 3
var topping_limit:
	get():
		if GameSetting.cheat_play_card_limit_is_max:
			return GameSetting.num_max_topping
		return min(_topping_limit,GameSetting.num_max_topping)

var score_mults = {}
var score_mult:
	get():
		var m = 100
		for sm in score_mults:
			m += score_mults[sm]
		return m/100.0
var score_mult_showing:
	get():
		var m = 100
		for sm in score_mults:
			m += score_mults[sm]
		return m

var hardpoints = []

func _ready():
	call_deferred("initialize")
	$AddedScore.add_theme_color_override("font_color", GameSetting.colors["normal"])
	hardpoints = [$topping_hardpoint1,$topping_hardpoint2,$topping_hardpoint3,$topping_hardpoint4,$topping_hardpoint5,$topping_hardpoint6]
	#draw_score()
	
	var i = 0
	for hp in hardpoints:
		hp.activate( i < topping_limit)
		i+=1
	
	EventBus.interaction_state_change.connect(_on_interaction_state_change)
func initialize():
	EventBus.kitchen__update_ramen.emit(self)
	
	
		
func add_score_mult(source, d,duplable=false):
	if not duplable or source not in score_mults: 	
		score_mults[source] = d
	else:
		score_mults[source] += d
	#draw_score()
	EventBus.kitchen__update_ramen.emit(self)
	#
func remove_score_mult(source):
	if source in score_mults:
		score_mults.erase(source)
	EventBus.kitchen__update_ramen.emit(self)
	
func get_score() -> int:
	return floor(get_base_score() * score_mult)
	
func get_base_score():
	var score = 0
	for topping in toppings:
		
		score += topping.get_score()
	return score
	
	
func alert_for_apply_topping(topping:ToppingCard):
	if topping in toppings:
		push_error(topping," is aleady applied")
		return
	toppings.append(topping)
	
func apply_topping(topping:ToppingCard):
	add_child(topping)
	hardpoints[toppings.size()-1].add(topping)
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	
	$AddedScore.visible = true
	$AddedScore.text = str(topping.get_score())
	var tween = create_tween()
	tween.tween_property($AddedScore, "position",Vector2(0,-50),GameSetting.aBeat/4*3).as_relative()
	await get_tree().create_timer(GameSetting.aBeat).timeout
	topping.visible  = false
	#await get_tree().create_timer(GameSetting.aBeat/2).timeout
	
	$ColorIcon.colors= topping.colors
	$ColorIcon.visible = true
	tween = create_tween()
	tween.tween_property($ColorIcon, "position",Vector2(0,-50),GameSetting.aBeat/4*3).as_relative()
	await get_tree().create_timer(GameSetting.aBeat).timeout
	
	var bullet = $ColorIcon.duplicate()
	add_child(bullet)
	EventBus.fly_to.emit(bullet,"ramen_color",GameSetting.aBeat/2)
	$ColorIcon.visible = false
	
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	bullet = $AddedScore.duplicate()
	add_child(bullet)
	EventBus.fly_to.emit(bullet,"ramen_color",GameSetting.aBeat/2)
	$AddedScore.visible = false
	
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	
	$AddedScore.position -= Vector2(0,-50)
	$ColorIcon.position -= Vector2(0,-50)
	topping.onoff(false)
	topping.z_index -= 1000
	#draw_score()
	
func add_topping_limit(d):
	_topping_limit += d
	EventBus.kitchen__update_ramen.emit(self)
	print_debug("_topping_limit ",_topping_limit)
	var i = 0
	for hp in hardpoints:
		hp.activate( i < topping_limit)
		i+=1
	
	#
#func get_last_color():
	#if toppings.size() == 0:
		#return []
		#
	#return toppings[toppings.size()-1].colors
	#
#func num_toppin():
	#return toppings.size()

func flash():
	$flash.visible = true
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$flash.visible = false
	#
#func apply_fever_bonus(bonus):
	#for topping in applied_toppings:
		#applied_toppings[topping] *= bonus
	#$NumberIndicator.visible = true
	#$NumberIndicator.set_number(bonus,2)
	#$NumberIndicator.add_prefix("x")
	#await get_tree().create_timer(GameSetting.aBeat*2).timeout
	#$NumberIndicator.visible = false
	## 演出をここに

func open():
	pass

func show_score():
	pass
	#$NumberIndicator.set_number(get_score())
	#$NumberIndicator.visible = true
	#await get_tree().create_timer(GameSetting.aBeat*2).timeout
	#$NumberIndicator.visible = false
#
#func draw_score():
	#var text = ""
	#text = str(get_base_score())
	#text +=  "x " + str(int(score_mult*100)) + "%"
	#text += " = " + str(get_score())
	#$indicator/Score.text = text

func finishing():
	for hp in hardpoints:
		hp.finalize()
	if toppings.size()<= 2:
		$"negi".global_position.y +=80
	
	$"negi_machine/2".visible = true
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	
	#await get_tree().create_timer(GameSetting.aBeat).timeout
	for i in [1,2,3]:
		$"negi_machine/2".visible = true
		$"negi_machine/1".visible = false
		if i == 3:
			break
		await get_tree().create_timer(GameSetting.aBeat/2).timeout
		$"negi_machine/2".visible = false
		$"negi_machine/1".visible = true
		await get_tree().create_timer(GameSetting.aBeat/2).timeout
		if i == 1:
			$"negi/1".visible = true
		if i == 2:
			$"negi/1".visible = false
			$"negi/2".visible = true
		
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$"negi_machine/1".visible = false
	$"negi_machine/2".visible = false
	

func get_ramen_name():
	var prefixes = {}
	for topping in toppings:
		var p = topping.data.prefix
		if p not in prefixes:
			prefixes[p] = [1,topping.get_score()]
		else:
			prefixes[p][0] += 1
			prefixes[p][1] += topping.get_score()
	var prefix = _choose_naming_element(prefixes)
	if prefix in prefixes:
		if prefixes[prefix][0] == 1:
			prefix = ""
	if prefix != "":
		prefix = tr(prefix)+"\n"
	
	var topping_name = ""
	
	var short_names = {}
	for topping in toppings:
		var n = topping.data.short_name
		if n not in short_names:
			short_names[n] = [topping.get_score(),1]
		else:
			short_names[n][0] += topping.get_score()
			short_names[n][1] += 1
			
	var topping_name1 = _choose_naming_element(short_names)
	var topping_name2 = ""
	if topping_name1 in short_names:
		if short_names[topping_name1][1] == 3:
			topping_name2 = "prefix_same_toppingg_2"
		elif short_names[topping_name1][1] >= 4:
			topping_name2 = "prefix_same_toppingg_3"
		else:
			short_names.erase(topping_name1)
			topping_name2 = _choose_naming_element(short_names)
	topping_name1 = tr(topping_name1)
	topping_name2 = tr(topping_name2)
	
	return prefix + topping_name1 +" "+topping_name2 +"\n"+ tr("nm_ramen")
	
func _choose_naming_element(naming_list)->String:
	var max1 = 0
	var max2 = 0
	var ans = ""
	for p in naming_list:
		if max1 <= naming_list[p][0]:
			if max2 <= naming_list[p][1]:
				ans = p
				max1 = naming_list[p][0]
				max2 = naming_list[p][1]
					
	return ans
	
var finalized = false
func finazile():
	finalized = true
	#scale = scale * Vector2(1.3,1.3)
	global_position.y += - 100 
	$name.visible = true
	$name.text = get_ramen_name()
	z_index += 1000
	
		
	$finalize_ve.visible = true
	$finalize_ve/a.visible = true
	$finalize_ve/b.visible = false
	for i in range(6):
		$finalize_ve/a.visible = not $finalize_ve/a.visible
		$finalize_ve/b.visible = not $finalize_ve/b.visible
		
		await get_tree().create_timer(GameSetting.aBeat*1).timeout

func _on_interaction_state_change(s):
	if finalized and s == InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE:
		$finalize_ve/click.visible = true
		$finalize_ve/click.text = ">>  click  <<"
		await get_tree().create_timer(GameSetting.aBeat/8).timeout
		$finalize_ve/click.text = ">> click <<"
		await get_tree().create_timer(GameSetting.aBeat/8).timeout
		$finalize_ve/click.text = ">>click<<"
