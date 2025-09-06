extends Area2D
class_name PlayArea

var cp:CardPlace
var type
var num_playable_cards:
	get():
		return GameState.run.get_num_play() + num_additional_play

var num_additional_play = 0

func _ready():
	type = CardPlace.Type.SELECTED
	cp = $CardPlace
	
	
func num_topping():
	return get_toppings().size()
	
func get_toppings()->Array[ToppingCard]:
	var res: Array[ToppingCard] = []
	res.assign( cp.get_cards(Card.Type.TOPPING) )
	return res
	
func get_next_color():
	if cp.cards.size() == 0:
		return []
	return cp.cards[cp.cards.size()-1].data.colors
	
func can_add_topping():
	GameState.run.get_num_play()
	#
	#for card in super.get_cards(Card.Type.TOPPING).size():
		#pass
		#for effect in card.data.topping_effects:
			
func put_draggable(new_card:Card, initial_position= global_position):
	new_card.lock_for_drag = true
	calc_effect()
	cp.put_draggable(new_card,initial_position)
	
	if new_card is ToppingCard:
		
		await new_card.move_to($/root/Main/toppingCardConsumePosition.global_position)
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		new_card.consume()
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		GameState.current_ramen.apply_topping(new_card)
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		await GameState.skill_manager().play_card(new_card, num_topping())
		
	cp._align_cards(true)
	new_card.visible = true
	EventBus.card_plaied.emit(new_card)
	
func remove_draggable(card:Card):
	cp.remove_draggable(card)
	calc_effect()
	
func can_put_draggable(card:ToppingCard):
	
	if not check_play_limit():
		EventBus.send_system_message.emit("HIT_PLAY_CARD_LIMIT",3)
		return false
	if not is_playable(card):
		EventBus.send_system_message.emit("THE_CARD_IS_UNPLAYABLE",3)
		return false
	return true
	
func calc_effect():
	reset_effect()
	
	for card in  get_toppings():
		card = card as ToppingCard
		for te in card.data.topping_effects:
			te.effect(self, card)
	

func reset_effect():
	num_additional_play = 0
	for c in get_toppings():
		c.set_score_mult(1.0)

#  over write
func check_play_limit():
	return 1 + get_toppings().size() <= num_playable_cards

func cleanup():	
	reset_effect()
	cp.cleanup()


	
func is_playable(card:ToppingCard):
	if not GameState.current_customer:
		return true
	var last_colors = get_next_color()
	
	var eq
	if card.data.colors.size() == 0:
		eq = false
	else:
		eq =  card.data.colors[0] in last_colors
	for ef in card.data.topping_effects: 
		eq = eq or ef.effect_id in GameSetting.wilid_card_effect_ids
	if last_colors.size() == 0:
		eq = false
		
	#eq = eq or GameSetting.cheat_all_cards_are_wild
	
	return eq
	
