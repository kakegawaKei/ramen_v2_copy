extends Node

enum Mode { IDLE, COOKING, REMOVE }
var mode: Mode = Mode.COOKING  # プレイヤーターン中の通常はSELECT
var player_turn: bool = true


var Cards_Hands:CardPlace
var Cards_Selecteds:CardPlace
var kitchen

func _ready() -> void:
	EventBus.interaction__card_clicked.connect(_on_card_clicked)
	EventBus.interaction__packbutton_clicked.connect(_on_packbutton_clicked)
	EventBus.kitchen__update_ramen.connect(_on_kitchen__update_ramen)
	EventBus.interaction__cooking_start_button_clicked.connect(_on_cooking_start_button_clicked)

	Cards_Hands = $/root/Main/kitchen/CardPlace
	Cards_Selecteds = $/root/Main/kitchen/SelectedCards
	kitchen =  $/root/Main/kitchen
	
	

func _on_card_clicked(_card: Node, info) -> void:
	print_debug("_on_card_clicked")
	if not player_turn:
		return  # プレイヤーターン外は何もしない
	if not _card is ToppingCard:
		push_error("It is not ToppingCard:", _card)
		return
	var card = _card as ToppingCard
		
	match mode:
		Mode.COOKING:
			print_debug(card.place.type)
			
			match card.place.type:
				CardPlace.Type.HAND:					
					card_goto(card,Cards_Selecteds)
				CardPlace.Type.SELECTED:					
					card_goto(card,Cards_Hands)

func card_goto(card:ToppingCard, cp:CardPlace):
	var gp = card.global_position
	
	if card.place.type == CardPlace.Type.SELECTED:
		GameState.current_ramen.remove_topping(card)	
	card.place.remove_card(card)		
	
	cp.add_card(card,gp)
	check_playable_cards()
	if cp.type == CardPlace.Type.SELECTED:
		GameState.current_ramen.add_topping(card)
		
	
func _on_packbutton_clicked(packbutton: Node, info) -> void:

	print_debug("_on_pack_clicked")
	if not player_turn:
		return  # プレイヤーターン外は何もしない

	match mode:
		Mode.COOKING:
			if not $/root/Main/kitchen/CardPlace.can_add_card():
				print_debug("card place is full")
				return
			#var cards:Array[Card] = []
			#cards.assign(packbutton.pack.open_pack())
			$/root/Main/kitchen/CardPlace.add_card(GameState.deck.draw(), packbutton.global_position)
			print(packbutton.global_position)
			check_playable_cards()
			
func _on_kitchen__update_ramen(ramen:Ramen)->void:
	check_playable_cards()
	
func check_playable_cards():
	var ramen = GameState.current_ramen
	
	if ramen:
		for card in Cards_Hands.get_cards(Card.Type.TOPPING):
			var last_colors = []
			if ramen.num_toppin() > 0:
				last_colors = ramen.get_last_color()
			else:
				last_colors = GameState.current_customer.data.colors
				
			var eq
			if card.data.colors.size() == 0:
				eq = false
			else:
				eq =  card.data.colors[0] in last_colors
			for ef in card.data.topping_effects: 
				eq = eq or ef.effect_id in GameSetting.wilid_card_effect_ids
			if last_colors.size() == 0:
				eq = false
			card.selectable(eq)
	else:
		for card in Cards_Hands.get_cards(Card.Type.TOPPING):
			card.selectable(true)

func _on_cooking_start_button_clicked(button):
	print_debug("_on_cooking_start_button_clicked")
	
	if mode != Mode.COOKING:
		return
		
	if GameState.current_ramen.num_toppin() == 0:
		return
		
	EventBus.state__start_cooking.emit()
	
