extends Node

enum Mode { IDLE, COOKING, REMOVE }
var mode: Mode = Mode.COOKING  # プレイヤーターン中の通常はSELECT
var player_turn: bool = true


var kitchen

## このノードはglobalで呼びだしている
func _ready() -> void:
	EventBus.interaction__card_clicked.connect(_on_card_clicked)
	EventBus.interaction__packbutton_clicked.connect(_on_packbutton_clicked)
	EventBus.kitchen__update_ramen.connect(_on_kitchen__update_ramen)
	EventBus.interaction__cooking_start_button_clicked.connect(_on_cooking_start_button_clicked)

	EventBus.interaction__delete_button_clicked.connect(_on_interaction__delete_button_clicked)
	#GameState.hands() = $/root/Main/kitchen/CardPlace
	#Cards_Selecteds = $/root/Main/kitchen/SelectedCards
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
					card_goto(card,GameState.play_area())
				CardPlace.Type.SELECTED:					
					card_goto(card,GameState.hands())
		Mode.REMOVE:
			match card.place.type:
				CardPlace.Type.HAND:				
					card.place.remove_card(card)
			

func card_goto(card:ToppingCard, cp:CardPlace):
	var gp = card.global_position
	
	
	
	if cp.type == CardPlace.Type.SELECTED and not cp.can_add_card():
		EventBus.send_system_message.emit("HIT_PLAY_CARD_LIMIT",3)
		return
			
	card.place.remove_card(card)		
	cp.add_card(card,gp)
	check_playable_cards()
		
	
func _on_packbutton_clicked(packbutton: Node, info) -> void:

	print_debug("_on_pack_clicked")
	if not player_turn:
		return  # プレイヤーターン外は何もしない

	match mode:
		Mode.COOKING:
			draw(true)
			
func _on_kitchen__update_ramen(ramen:Ramen)->void:
	check_playable_cards()
	
func check_playable_cards():
	var ramen = GameState.current_ramen
	
	match mode:
		Mode.COOKING:
			if ramen:
				for card in GameState.hands().get_cards(Card.Type.TOPPING):
					var last_colors = GameState.play_area().get_next_color()
					
					var eq
					if card.data.colors.size() == 0:
						eq = false
					else:
						eq =  card.data.colors[0] in last_colors
					for ef in card.data.topping_effects: 
						eq = eq or ef.effect_id in GameSetting.wilid_card_effect_ids
					if last_colors.size() == 0:
						eq = false
						
					eq = eq or GameSetting.cheat_all_cards_are_wild
					card.selectable(eq)
			else:
				for card in GameState.hands().get_cards(Card.Type.TOPPING):
					card.selectable(true)
		Mode.REMOVE:
			for card in GameState.hands().get_cards(Card.Type.TOPPING):
				card.selectable(true)
		

func _on_cooking_start_button_clicked(button):
	print_debug("_on_cooking_start_button_clicked")
	
	if mode != Mode.COOKING:
		return
		
	if GameState.play_area().num_topping() == 0:
		return
		
	EventBus.state__start_cooking.emit()
	
func _on_interaction__delete_button_clicked():
	print_debug("_on_interaction__delete_button_clicked")
	match mode:
		Mode.COOKING:
			mode_change(Mode.REMOVE)
		Mode.REMOVE:
			mode_change(Mode.COOKING)

func mode_change(m):
	mode = m
	check_playable_cards()


func draw(pay_cost):
	check_playable_cards()
	
	if not GameState.hands().can_add_card():
		EventBus.send_system_message.emit("HANDS_IS_FULL", GameSetting.aBeat*4)
		return
	#var cards:Array[Card] = []
	#cards.assign(packbutton.pack.open_pack())
	
	if not GameState.stage.drawable() and pay_cost:
		EventBus.send_system_message.emit("CANT_PAY_DRAW_COST", GameSetting.aBeat*4)
		return
	if pay_cost:
		GameState.stage.pay_draw_cost()
	GameState.hands().add_card(GameState.deck.draw(),$/root/Main/kitchen/PackButtom.global_position)
	check_playable_cards()
