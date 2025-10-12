extends Node

enum State { IDLE, PLAYING, REMOVE, INTERMISSION }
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
	kitchen =  $/root/Main/kitchen
	
	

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
		State.INTERMISSION:
			if info.pressed:
				hold_dragging_card(draggable)
			else:
				release_dragging_card()
					
# ON_STAGE
func release_dragging_card():
	if dragging_card:
		if not dragging_card.destination:					
			dragging_card.back_to_origin()
			dragging_card = null
		elif dragging_card.destination:			
			var c = dragging_card
			dragging_card = null		
			put_draggable_on(c, c.destination)	
	EventBus.pointer_release_item.emit(dragging_card)
	
func hold_dragging_card(card):
	dragging_card = card
	drag_offset = card.global_position - card.get_global_mouse_position()
	dragging_card.origin = card.global_position
	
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
				
	set_state(State.IDLE)
	draggable.leave_current_loccation()
	destination.put_draggable(draggable,gp)
	set_state(State.PLAYING)
		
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
	
	if not GameState.hands().can_draw():
		EventBus.send_system_message.emit("HANDS_IS_FULL", GameSetting.aBeat*4)
		return
	#var cards:Array[Card] = []
	#cards.assign(packbutton.pack.open_pack())
	
	var card = GameState.deck.draw()
	GameState.hands().add_card(card,$/root/Main/kitchen/Deck.global_position)
	await EventBus.card_move_finished
	check_playable_cards()
	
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
#
#func check_overlay_activatable(a:Area2D):
	#if not overlay_root:
		#overlay_root = a
		#return true
	#
	#var p = a.get_parent()
	#while p:
		#if p == overlay_root:
			#return true
			#
		#p = p.get_parent()
		#
	##if a not in overlay_waiting_stack:
		##overlay_waiting_stack.append(a)
	#overlay_root._on_mouse_exited()
	#overlay_root = a
	#return true
		#
#func deactivate_overlay(a:Area2D):
	#if overlay_root == a:
		#overlay_root = null
	##overlay_waiting_stack.erase(a)
	##
	##var next_overlay = overlay_waiting_stack.pop_front()
	##if next_overlay:
		##if next_overlay.get_tree():
			##if next_overlay.has_method("_on_mouse_enterd"):
				##next_overlay._on_mouse_entered()
	##

func holding(x):
	return dragging_card  == x
