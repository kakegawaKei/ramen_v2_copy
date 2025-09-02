extends Node

enum State { IDLE, PLAYING, REMOVE }
var state: State = State.IDLE
var player_turn: bool = true


var kitchen

var dragging_card = null
var drag_offset
var mouse_inside_window = true

enum DrawTiming {REFILL,TRASH,INITIAL_REFILL}


## このノードはglobalで呼びだしている
func _ready() -> void:
	EventBus.interaction__card_clicked.connect(_on_card_clicked)
	#EventBus.interaction__packbutton_clicked.connect(_on_packbutton_clicked)
	#EventBus.kitchen__update_ramen.connect(_on_kitchen__update_ramen)
	EventBus.card_plaied.connect(_on_card_plaied)
	EventBus.interaction__cooking_start_button_clicked.connect(_on_cooking_start_button_clicked)

	#EventBus.interaction__delete_button_clicked.connect(_on_interaction__delete_button_clicked)
	#GameState.hands() = $/root/Main/kitchen/CardPlace
	#Cards_Selecteds = $/root/Main/kitchen/SelectedCards
	kitchen =  $/root/Main/kitchen
	
	

func _on_card_clicked(_card: Node, info) -> void:
	info = info as ClickInfo
	print_debug("_on_card_clicked")
	if not player_turn:
		return  # プレイヤーターン外は何もしない
	if not _card is ToppingCard:
		push_error("It is not ToppingCard:", _card)
		return
	var card = _card as ToppingCard
		
	match state:
		State.PLAYING:
			
			if info.pressed:
				hold_dragging_card(card)
			else:
				release_dragging_card()
			#
			#match card.place.type:
				#CardPlace.Type.HAND:					
					#card_goto(card,GameState.play_area())
				#CardPlace.Type.SELECTED:					
					#card_goto(card,GameState.hands())
					
			
func release_dragging_card():
	if dragging_card:
		if not dragging_card.destination:					
			dragging_card.move_to(dragging_card.origin, GameSetting.aBeat/4)
		elif dragging_card.destination:					
			card_goto(dragging_card, dragging_card.destination)
		dragging_card = null
		
func hold_dragging_card(card):
	dragging_card = card
	drag_offset = card.global_position - card.get_global_mouse_position()
	dragging_card.origin = card.global_position
		
func _unhandled_input(event: InputEvent) -> void:
	if dragging_card and event is InputEventMouseMotion:
		dragging_card.global_position = dragging_card.get_global_mouse_position() + drag_offset

func card_goto(card:ToppingCard, cp):
	var gp = card.global_position
	if not cp.has_method("add_card"):
		return
	
	if cp.has_method("can_add_card"):
		if not cp.can_add_card(card):
			card.move_to(dragging_card.origin, GameSetting.aBeat/4)
			return 
				
	set_state(State.IDLE)
	card.place.remove_card(card)		
	cp.add_card(card,gp)
	set_state(State.PLAYING)
		
	#
#func _on_packbutton_clicked(packbutton: Node, info) -> void:
#
	#print_debug("_on_pack_clicked")
	#if not player_turn:
		#return  # プレイヤーターン外は何もしない
#
	#match state:
		#State.PLAYING:
			#draw(true)
			#
func _on_card_plaied(card)->void:
	print_debug("_on_card_plaied")
	check_playable_cards()
	
func check_playable_cards():
#
	#match state:
		#State.PLAYING:
	for card in GameState.hands().get_cards(Card.Type.TOPPING):
		var eq = GameState.play_area().is_playable(card)
		card.selectable(eq)
		
func _on_cooking_start_button_clicked(button):
	print_debug("_on_cooking_start_button_clicked")
	
	if state != State.PLAYING:
		return
		
	
			
	if GameState.play_area().num_topping() == 0:
		return
		
	EventBus.state__start_cooking.emit()
	

func set_state(s):
	state = s


func drawcard(timing:DrawTiming):
	
	if not GameState.hands().can_add_card():
		EventBus.send_system_message.emit("HANDS_IS_FULL", GameSetting.aBeat*4)
		return
	#var cards:Array[Card] = []
	#cards.assign(packbutton.pack.open_pack())
	
	var card = GameState.deck.draw()
	await GameState.hands().add_card(card,$/root/Main/kitchen/Deck.global_position)
	check_playable_cards()
	
	match timing:
		DrawTiming.TRASH:
			GameState.skill_manager().after_trash(card)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_MOUSE_ENTER:
			mouse_inside_window = true
		NOTIFICATION_WM_MOUSE_EXIT:
			mouse_inside_window = false
			release_dragging_card()

		NOTIFICATION_APPLICATION_FOCUS_OUT:
			# アプリがフォーカスを失った場合もドラッグを終了したいなら
			mouse_inside_window = false
			release_dragging_card()
