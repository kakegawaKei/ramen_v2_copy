extends Node2D

enum State { IDLE, PLAYING, STAGE_RESULT, INTERMISSION,CARD_PLAIED,WAIT_FOR_CLICK_SOMEWHERE,EVENT,BUYING_EFFECT }
var state: State = State.IDLE

var kitchen

var dragging_card = null
var drag_offset
var mouse_inside_window = true

#var overlay_root:Area2D
#var overlay_waiting_stack:Array[Area2D] = []

enum DrawTiming {REFILL,TRASH,INITIAL_REFILL,SKILL}


## このノードはglobalで呼びだしている
func _ready() -> void:
	EventBus.draggable_clicked.connect(_on_draggable_clicked)
	EventBus.card_plaied.connect(_on_card_plaied)
	EventBus.interaction__cooking_start_button_clicked.connect(_on_cooking_start_button_clicked)
	kitchen =  %kitchen
	
	

func _on_draggable_clicked(draggable: Node, info) -> void:
	info = info as ClickInfo
	print_debug("_on_draggable_clicked")
	
	#if not _card is ToppingCard:
		#push_error("It is not ToppingCard:", _card)
		#return
	#var card = _card as ToppingCard
		#
	match state:
		State.PLAYING:
			if info.pressed:
				hold_dragging_card(draggable)
			else:
				release_dragging_card()
		State.CARD_PLAIED:
			if info.pressed:
				hold_dragging_card(draggable)
			else:
				release_dragging_card()
		State.INTERMISSION:
			if info.pressed:
				hold_dragging_card(draggable)
			else:
				release_dragging_card()
					
# ON_STAGE
func release_dragging_card():
	if dragging_card:
		if not dragging_card.destination:		
			dragging_card.z_index -= 10			
			dragging_card.back_to_origin()
			dragging_card = null
		elif dragging_card.destination:			
			var c = dragging_card
			dragging_card.z_index -= 10
			dragging_card = null		
			put_draggable_on(c, c.destination)	
	EventBus.pointer_release_item.emit(dragging_card)
	
func hold_dragging_card(card):
	dragging_card = card
	drag_offset = card.global_position - card.get_global_mouse_position()
	dragging_card.origin = card.global_position
	card.z_index += 10
	
	
	if dragging_card.get_parent().has_method("child_is_held"):
		dragging_card.get_parent().child_is_held(card)
	
	EventBus.pointer_hold_item.emit(card)
	
	
		
func _unhandled_input(event: InputEvent) -> void:
	if dragging_card and event is InputEventMouseMotion:
		dragging_card.global_position = dragging_card.get_global_mouse_position() + drag_offset

func put_draggable_on(draggable:Node2D, destination):
	print_debug("put_draggable_on",draggable,destination)
	var gp = draggable.global_position
	if not destination.has_method("put_draggable"):
		return
	
	if destination.has_method("can_put_draggable"):
		if not destination.can_put_draggable(draggable):
			draggable.back_to_origin()
			return 
				
	#await draggable.leave_current_loccation()
	await destination.put_draggable(draggable,gp)
		
	#
func _on_card_plaied(card)->void:
	print_debug("_on_card_plaied")
	check_playable_cards()
	
func check_playable_cards():
#
	#match state:
		#State.PLAYING:
	for card in GameState.hands().get_cards(Card.Type.TOPPING):
		_check_playable_card(card)
		
func _check_playable_card(card):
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
	if s != State.CARD_PLAIED:
		GameSetting.beat_mult = 1
	state = s
	EventBus.interaction_state_change.emit(s)



func drawcard(timing:DrawTiming):
	
	if not GameState.hands().can_draw():
		EventBus.send_system_message.emit("HANDS_IS_FULL", GameSetting.aBeat*4)
		return
	#var cards:Array[Card] = []
	#cards.assign(packbutton.pack.open_pack())
	
	var card = GameState.deck.draw()
	GameState.hands().add_card(card,get_tree().get_first_node_in_group("deck").global_position)
	card.rotation = -15.0/180*PI
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	_check_playable_card(card)
	
	await GameState.skill_manager().after_draw(card)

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
			
func grabbing():
	if dragging_card: return true
	return false
	
func fast_forward(mult  =16):
	GameSetting.beat_mult = mult
func super_fast_forward():
	GameSetting.beat_mult = -1
	
func is_fast_forward():
	return GameSetting.beat_mult > 1

func holding(x):
	return dragging_card  == x

func lock(key):
	pass
	
func unlock():
	pass
