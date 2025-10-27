class_name Deck
var deck_card_list:Array
var idx = 0

func init():
	self.deck_card_list = GameState.run.make_deck_card_list()
	shuffle()
	
func shuffle():
	idx = 0
	
	for i in 100:
		var x = GameState.rng.randi_range(0,deck_card_list.size()-1)
		var y = GameState.rng.randi_range(0,deck_card_list.size()-1)
		_swap(x,y)
		
	if GameSetting.cheat_fixed_initial_hand_card.size() > 0:
		deck_card_list = GameSetting.cheat_fixed_initial_hand_card + deck_card_list
	if GameState.run.stage_idx == 1 and GameSetting.tutorial_active:
		deck_card_list = GameSetting.tutorior_card_set+GameSetting.tutorior_card_set_2 + deck_card_list
		
func add_cards_at_front(cards):
	deck_card_list = cards + deck_card_list.slice(idx)
	idx = 0
	
	
func _swap(x,y):
	var tmp = deck_card_list[x]
	deck_card_list[x] = deck_card_list[y]
	deck_card_list[y] = tmp
	
func draw() ->ToppingCard:
	
	var topping_id = deck_card_list[idx]
	idx += 1
	if idx >= deck_card_list.size():
		shuffle()

	var card = Loader.topping_loader.create_topping_card(topping_id)	
	return card
