extends CardPlace
class_name PlayArea

var num_playable_cards:
	get():
		return GameState.run.get_num_play() + num_additional_play

var num_additional_play = 0

func _ready():
	type = CardPlace.Type.SELECTED
	
func num_topping():
	return get_toppings().size()
	
func get_next_color():
	if cards.size() == 0:
		return []
	return cards[cards.size()-1].data.colors
	
func can_add_topping():
	GameState.run.get_num_play()
	#
	#for card in super.get_cards(Card.Type.TOPPING).size():
		#pass
		#for effect in card.data.topping_effects:
			
func add_card(new_card:Card, initial_position= global_position):
	new_card.lock_for_drag = true
	super.add_card(new_card,initial_position)
	calc_effect()
	
func remove_card(card:Card):
	super.remove_card(card)
	calc_effect()
	
func calc_effect():
	reset_effect()
	
	for card in  get_toppings():
		card = card as ToppingCard
		for te in card.data.topping_effects:
			te.effect(self, card)
	
func get_toppings()->Array[ToppingCard]:
	var res: Array[ToppingCard] = []
	res.assign( get_cards(Card.Type.TOPPING) )
	return res

func reset_effect():
	num_additional_play = 0
	for c in get_toppings():
		c.set_score_mult(1.0)

#  over write
func can_add_card():
	return 1 + get_toppings().size() <= num_playable_cards

func reset():
	reset_effect()
