extends SellingItem
class_name Skill

var activate_timing
var deactivate_timing
var count_down_timing
var counter = 0
var count_up = false

var skill_name
var desc = "empty"

var _cds = 0
var _cds__x = 0
var count_donw_steps:
	get():
		return _calc_cds()
	set(v):
		if v is int or v is float:
			_cds = v
		else:
			v = v as String
			if v.match("calc=*-lv"):
				var x = v.split("=")[1]
				x = x.split("-")[0]
				_cds__x = int(x)
			elif v == "COUNT_UP":
				count_up = true
				_cds = 0
			else:
				push_error("invalid_count_donw_steps ",v)
				_cds = 0
func _calc_cds(one_lv_inc=false):
	if _cds__x == 0:
		return int(_cds)
	else:
		var x = int(one_lv_inc)
		return _cds__x-lv-x
	
	
var count_down_timer
var is_halt = false

var halt_reboot_timing
var halt_timing

#var effect_params = {}
var skill_id
var condition_id
var n:int
var m:int
var x:int = 1
var a:int = 0
var lv:int = 1
var effect_id
var max_lv:int = 1

var halt_condition_id
var halt_m

enum Mode {BUY, ACTION,UPDATE}
var _mode
var mode:
	set(m):
		_mode = m
		match _mode:
			Mode.ACTION:
				if count_donw_steps == 0 and not count_up:
					$CountDown.visible = false
				else:
					$CountDown.visible = true
					update_count_down_indicator()
					
				lock_for_drag = true
			Mode.BUY:
				$CountDown.visible = false
				lock_for_drag = false
				$Price.text = "$" + str(selling_price())
			Mode.UPDATE:
				$CountDown.visible = false
				lock_for_drag = false
	get():
		return _mode
		
var skill_remove_fee:int = 0
var not_for_sale

func _ready():
	init()
	super._ready()
	call_deferred("overlay_pos_align")
	
func overlay_pos_align():
	
	if global_position.y >= GameSetting.world_heigh / 2 * 1:
		$OverlayWindow.global_position.y -= 125
		#pass
	#if global_position.x >= GameSetting.world_width / 2 * 1:
		#$overlayGuidance.global_position.x -= GameSetting.card_width *2
		#$CardPlace.global_position.x -= GameSetting.card_width *2
		#pass
	
func init(m = Mode.ACTION):
	count_down_timer = count_donw_steps
	mode = m
	$name.text = tr(skill_name)
	#print(skill_id,activate_timing,"ddddddddddddddddddddddddddddddd")
		
func trigger(timing, trigger_card:ToppingCard):
	
	if timing == halt_reboot_timing:
		skill_halt(false)
		
	if timing == halt_timing and _check_condition(trigger_card, halt_m):
		skill_halt(true)
		
	if timing != count_down_timing and timing != activate_timing:
		return
	if not _check_condition(trigger_card,m):
		return
	
	if timing == count_down_timing:
		await count_down()
		
	if timing == activate_timing:
		if count_down_timer == 0 or count_donw_steps == 0:
			await skill_activate(trigger_card)
			if not count_up:
				count_down_timer = count_donw_steps
			update_count_down_indicator()
	return
	
func fire_icon(target):
	
	var fly_time = GameSetting.aBeat/2
	if activate_timing != "after_draw":
		await get_tree().create_timer(fly_time).timeout
	var icon = $active.duplicate()
	add_child(icon)
	icon.global_position = global_position
	if target is String:
		EventBus.fly_to.emit(icon, target,fly_time)
	else:
		EventBus.fly_to_position.emit(icon, target.global_position,fly_time)
	await get_tree().create_timer(fly_time*2).timeout
	return
	
func skill_activate(trigger_card:ToppingCard):
	if is_halt:
		return
	img_switch("active")
	match effect_id:
		"give_score_bonus_to_card":
			await fire_icon(trigger_card)
			trigger_card.add_score_bonus(x*lv+a)
		#"give_score_mult_to_card":
			#trigger_card.add_score_mult(x*lv/100.0)
		"give_score_mult_to_ramen":
			await fire_icon("ramen")
			GameState.current_ramen.add_score_mult(self, x*lv+a,true)
		"get_cash":
			await fire_icon("cash")
			GameState.run.add_cash(x*lv+a)
		"draw_card":
			await fire_icon("deck")
			InteractionController.drawcard(InteractionController.DrawTiming.SKILL)	
		"add_hand_limit":
			await fire_icon("deck")
			GameState.stage.add_hand_limit(lv*x+a)
		"give_score_mult_to_card":
			await fire_icon(trigger_card)
			trigger_card.mult_score_mult( (x*lv+a)/100.0+1.0)
			
		"unique_give_score_from_trashed_card":
			var target 
			for c in GameState.hands().cards:
				if not target:
					target = c 
				if c.get_score() > target.get_score():
					target = c
			var v = floori(trigger_card.get_score() * get_lv_x_a()/100.0)
			if v > 0:
				await fire_icon(target)
				target.add_score_bonus( v )
				print("unique_give_score_from_trashed_card ", v)
			
		"unique_no_trash_card_score_boosting":
			if counter > 0:
				await fire_icon(trigger_card)
				trigger_card.add_score_bonus(counter)
		"inc_topping_limit":
			await fire_icon("domburi")
			GameState.current_ramen.add_topping_limit(1)
		"unique_give_score_mult_to_ramen_from_a_number_of_same_color_cards":
			var card_count = 0 
			for c in GameState.hands().cards + GameState.hands().temporary_leaving_cards:
				if c.colors[0] == trigger_card.colors[0]:
					card_count += 1
			if card_count > 0:
				await fire_icon("ramen")
				GameState.current_ramen.add_score_mult(self, (x*lv+a) * card_count,true)
			
	img_switch("normal")
			
	return

func skill_halt(v):
	print_debug(skill_id, " halt ", v)
	is_halt = v
	if is_halt:
		if GameState.current_ramen:
			GameState.current_ramen.remove_score_mult(self)
		counter = 0
		update_count_down_indicator()
		img_switch("halt")
	else:
		img_switch("normal")

func get_lv_x_a(one_lv_up = false):
	if not one_lv_up:
		return lv * x+a
	else:
		return (lv+1)*x+a

func _check_condition(card:ToppingCard,given_m):
	print_debug("_check_condition")
	match condition_id:
		"play_m_or_less":
			return GameState.play_area().num_topping() <= given_m
		"play_m_or_over":
			print_debug(GameState.play_area().num_topping())
			return GameState.play_area().num_topping() >= given_m
		"is_fever":
			return GameState.stage.is_fever()
		"card_rarity_m_or_less":
			return card.rarity() <= given_m
		"card_rarity_m_or_over":
			return card.rarity() >= given_m
		"card_rarity_equal_to_m":
			return card.rarity() == given_m
		"card_has_playable_color":
			return card.colors[0] == GameState.play_area().get_next_color()[0]
		"last_customer_is_unhappy":
			if GameState.stage.customer_results.size() == 0:
				return false
			else:
				var r = GameState.stage.get_latest_customer_result().is_cleard
				return not r
	return true

func count_down():
	if is_halt:
		return
		
	if count_up:
		counter += get_lv_x_a()
		print_debug(skill_id," count up ",counter)
	else:
		count_down_timer -= 1
		print_debug(skill_id," count down ",count_down_timer)
		
	update_count_down_indicator()
		
func overlay_show():
	
	$OverlayWindow.text = get_desc()
	$OverlayWindow.visible=true
func overlay_hide():
	$OverlayWindow.visible=false
	
func get_desc(one_lv_up = false):
	var nm_lv = tr(skill_name) + "  Lv "+str(lv) + "/" + str(max_lv)
	var desc_f =  tr(desc) as String
	if not one_lv_up:
		desc_f = desc_f.replace("{lv*x+a}", str(get_lv_x_a(one_lv_up)))
		desc_f = desc_f.replace("{count_donw_steps}", str(_calc_cds(one_lv_up)))
	else:
		var p = "[color=dark_orange][b]"
		var s = "[/b][/color]"
		desc_f = desc_f.replace("{lv*x+a}", p+str(get_lv_x_a(one_lv_up))+s)
		desc_f = desc_f.replace("{count_donw_steps}", p+str(_calc_cds(one_lv_up))+s)
		nm_lv = tr(skill_name) + "  Lv "+p+str(lv+1) +s+ "/" + str(max_lv)
	desc_f = desc_f.replace("{m}", str(m))
	desc_f = desc_f.replace("{counter}", str(counter))
	desc_f = desc_f.replace("{count_donw_steps}", str(_calc_cds(one_lv_up)))
	desc_f = desc_f.replace("{x}",str(x))
	desc_f = desc_f.replace("{skill_remove_fee}",str(skill_remove_fee))
	return nm_lv + "\n"+desc_f
	
func selling_price()->int:
	return GameSetting.skill_price

func my_copy():
	var d = Loader.skill_loader.create_skill(skill_id)
	d.lv = lv
	d.count_down_timer = count_down_timer
	d.counter = counter
	d.is_halt = is_halt
	
	return d

func update_count_down_indicator():
	if not count_up:
		$CountDown.text = str(count_down_timer)
	else:
		$CountDown.text = str(counter)

func on_clicked(event: InputEvent) -> void:
	super.on_clicked(event)
	if lock_for_drag:
		return
	if event is InputEventMouseButton and event.pressed:
		overlay_hide()
		
	elif event is InputEventMouseButton and not event.pressed:
		overlay_hide()
		
func get_skill_remove_fee():
	return skill_remove_fee

func img_switch(key):
	for type in ["active","normal","halt"]:
		find_child(type).visible = key == type
