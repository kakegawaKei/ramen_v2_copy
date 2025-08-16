extends Node

enum Mode { IDLE, COOKING, REMOVE }
var mode: Mode = Mode.COOKING  # プレイヤーターン中の通常はSELECT
var player_turn: bool = true


var Cards_Hands
var Cards_Selecteds
var kitchen

func _ready() -> void:
	EventBus.interaction__card_clicked.connect(_on_card_clicked)
	EventBus.interaction__packbutton_clicked.connect(_on_packbutton_clicked)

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
		kitchen.get_ramen().remove_topping(card.data)	
	card.place.remove_card(card)		
	
	cp.add_card(card,gp)
	if cp.type == CardPlace.Type.SELECTED:
		kitchen.get_ramen().add_topping(card.data)
		
	
func _on_packbutton_clicked(packbutton: Node, info) -> void:

	print_debug("_on_pack_clicked")
	if not player_turn:
		return  # プレイヤーターン外は何もしない

	match mode:
		Mode.COOKING:
			if not $/root/Main/kitchen/CardPlace.can_add_pack(packbutton.pack):
				print_debug("card place is full")
				return
			var cards = packbutton.pack.open_pack()
			$/root/Main/kitchen/CardPlace.add_cards(cards, packbutton.global_position)
			print(packbutton.global_position)
				
