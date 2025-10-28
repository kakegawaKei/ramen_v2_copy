extends DraggingArea
class_name PlayArea

var type

var num_additional_play = 0
var ramen:Ramen

var customer_card:CustomerCard

var stocked_effects:Array[ToppingEffect] = []
var locked = false

func _ready():
	type = CardPlace.Type.SELECTED
	
	EventBus.pointer_hold_item.connect(_on_pointer_hold_item)
	EventBus.pointer_release_item.connect(_on_pointer_release_item)
	EventBus.find_draggable_destination.connect(_on_find_draggable_destination)
	EventBus.remove_draggable_destination.connect(_on_remove_draggable_destination)
	
	
func set_ramen(r:Ramen):
	ramen = r
	
	#ramen.get_parent().remove_child(ramen)        # aからbを外す
	add_child(ramen)  
	ramen.global_position =$ramen_position.global_position
	
func num_topping():
	return get_toppings().size()
	
func get_toppings()->Array[ToppingCard]:
	if not ramen:
		return []
	return ramen.toppings
	
func get_next_color():
	if not ramen or ramen.toppings.size() == 0:
		if not customer_card:
			return []
		else:
			return customer_card.data.colors
	return ramen.toppings[ramen.toppings.size()-1].colors
	
func can_add_topping():
	GameState.run.get_num_play()
	#
	#for card in super.get_cards(Card.Type.TOPPING).size():
		#pass
		#for effect in card.data.topping_effects:
			
var card_playing_queue = []
var put_draggable_is_running = false
func put_draggable(new_card, initial_position= global_position):
	if new_card is ToppingCard and not GameState.current_ramen:
		return false
	new_card.lock_for_drag = true
	new_card.lock_for_move = true
	var aleardy_put_draggable_is_running = put_draggable_is_running
	put_draggable_is_running  = true
	InteractionController.set_state(InteractionController.State.CARD_PLAIED)
	#calc_effect()
	card_playing_queue.append(new_card)
	if aleardy_put_draggable_is_running:
		new_card.global_position = $card_queue_pos.global_position + Vector2(30,30) * card_playing_queue.size()
					
		InteractionController.fast_forward(2)
		return
	
	while card_playing_queue.size() > 0:
		var card = card_playing_queue.pop_front()
		var sucseed_to_play = await _put_draggable(card)
		if not sucseed_to_play:
			for c in card_playing_queue + [card]:
				c.lock_for_move = false
				c.lock_for_drag = false
			GameState.hands()._align_cards(false)
			card_playing_queue = []
			
		
	InteractionController.set_state(InteractionController.State.PLAYING)
	put_draggable_is_running = false
	
func _put_draggable(new_card):
	if new_card is ToppingCard:
		new_card = new_card as ToppingCard
		if not can_play(new_card):
			return false
		
		new_card.leave_current_loccation()
		add_child(new_card)
		new_card.global_position = $/root/Main/toppingCardConsumePosition.global_position
		new_card.z_index += 100
		
		await play_card(new_card)
		#await get_tree().create_timer(GameSetting.aBeat*1).timeout
		#new_card.onoff(false)
		#new_card.visible = false
	
	EventBus.card_plaied.emit(new_card)
	card_playing_queue.erase(new_card)
	
func set_customer_card(new_card):
	if new_card is CustomerCard:
		#new_card.leave_current_loccation()
		add_child(new_card)
		customer_card = new_card
		customer_card.global_position = $customer_card_position.global_position
		customer_card.z_index = $customer_card_position.z_index
		
		
	EventBus.card_plaied.emit(new_card)
	card_playing_queue.erase(new_card)
	
	return true
	
	
func play_card(card:ToppingCard):	
	
	await GameState.skill_manager().just_before_card_play(card)
	GameState.current_ramen.alert_for_apply_topping(card)
	await card.ready_to_opening()
	
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	for e in stocked_effects:
		await e.apply_effect_to_card(card)
	#await get_tree().create_timer(GameSetting.aBeat*1).timeout
	await card.consume()
	#await get_tree().create_timer(GameSetting.aBeat*1).timeout
	remove_child(card)
	await GameState.current_ramen.apply_topping(card)
	
	
	for effect in card.data.topping_effects:
		if effect.duration > 0:
			stocked_effects.append(effect)
			EventBus.ramen_effect_added.emit(ramen)
		await effect.apply_effect_to_ramen(ramen)
		
	for e in stocked_effects:
		await e.apply_effect_to_hand()
	await GameState.skill_manager().play_card(card, num_topping())
		
	EventBus.kitchen__update_ramen.emit(GameState.current_ramen)
	
	return
	

func remove_draggable(card):
	pass
	
func can_put_draggable(card, warning = true):
	if not GameState.current_ramen:
		return false
	if locked:
		return false
	return card is ToppingCard
	
func can_play(card, warning = true):
	if not check_play_limit():
		if warning:
			EventBus.send_system_message.emit("HIT_PLAY_CARD_LIMIT",1)
		return false
	if not is_playable(card):
		if warning:
			EventBus.send_system_message.emit("THE_CARD_IS_UNPLAYABLE",1)
		return false
	return true
	#
#func calc_effect():
	#reset_effect()
	#
	#for card in  get_toppings():
		#card = card as ToppingCard
		#for te in card.data.topping_effects:
			#te.effect(self, card)
	

#  over write
func check_play_limit():
	if not ramen:
		return 1
	return 1 + get_toppings().size() <= ramen.topping_limit

func cleanup():	
	if customer_card:
		customer_card.queue_free()
		customer_card = null
	
	for e in stocked_effects:
		e.duration = -100
		e.apply_effect_to_hand()
	stocked_effects = []
	card_playing_queue = []


	
func is_playable(card:ToppingCard):
	if GameSetting.cheat_all_cards_are_wild:
		return true
	if not GameState.current_customer:
		return true
	var last_colors = get_next_color()
	
	if get_toppings().size() > 0:
		for ef in get_toppings()[-1].data.topping_effects:
			if ef.effect_id == "ef_stopper":
				return false
		
	var eq
	if card.colors.size() == 0:
		eq = false
	else:
		eq =  card.colors[0] in last_colors
		
	for ef in card.data.topping_effects: 
		eq = eq or ef.effect_id in GameSetting.wilid_card_effect_ids 
	
	for ef in stocked_effects:
		eq = eq or (ef.effect_id == "ef_change_next_color" and ef.duration > 0)
	if last_colors.size() == 0:
		eq = false
		
	#eq = eq or GameSetting.cheat_all_cards_are_wild
	
	return eq
	
func num_playable_topping():
	return ramen.topping_limit - get_toppings().size()

# player action guidance

func _on_pointer_hold_item(item):
	if is_instance_of(item,ToppingCard): 
		img_activate()
	
func _on_pointer_release_item(item):
	img_deactivate()


func _on_find_draggable_destination(area, draggable):
	if area == self:
		img_focus()
func _on_remove_draggable_destination(area, draggable):
	img_unfocus()

func img_activate():
	$guide.visible = true
	$focus.visible = false
	
func img_deactivate():
	$guide.visible = false
	$focus.visible = false
	
func img_focus():
	$focus.visible = true
	
func img_unfocus():
	$focus.visible = false

func lock(is_lock):
	locked = is_lock
