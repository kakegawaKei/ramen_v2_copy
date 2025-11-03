extends Area2D
class_name CardPlace

enum Type  {NONE, HAND, SELECTED, TRASH}

@export var n_rows = 2
@export var n_columns = 6
@export var card_limit = 24
@export var type:= Type.NONE
@export var fixed_span:= false
@export var curve:= false

var cards: Array[Card] = []
var temporary_leaving_cards: Array[Card] = []

func add_card(new_card:Card, initial_position= null, move_instant=false):
	if not initial_position:
		initial_position = global_position
	var res = _add_card(new_card,initial_position,move_instant)
	
	if  GameState.play_area():
		var eq = GameState.play_area().is_playable(new_card)
		new_card.selectable(eq)
	return res 
	#
#func put_draggables(new_cards: Array[Card], initial_position= global_position):
	#var align_instant = false
	#if not initial_position:
		#initial_position= global_position
		#align_instant = true
	#for c in new_cards:
		#_put_draggable(c,initial_position)
	#_align_cards(align_instant)
	
func card_num():
	#print( cards.size() ,"  ", temporary_leaving_cards.size())
	return cards.size() + temporary_leaving_cards.size()
	
func _add_card(card:Card, initial_position, move_instant=false):
	if card_num() >= card_limit:
		push_error(self,"Hits card limitation ",card_limit)
		return false
	if card in temporary_leaving_cards:
		temporary_leaving_cards.erase(card)
	cards.append(card)
	add_child(card)  
	card.global_position = initial_position
	card.place = self
	card.selectable(true)
	if move_instant:
		card.move_to(_get_card_pos(card),0,_get_card_rotation(card))
	else:
		card.move_to(_get_card_pos(card),GameSetting.aBeat,_get_card_rotation(card))
	return true
	#card.get_parent().remove_child(card)        # aからbを外す
	
func remove_card(card:Card):
	cards.erase(card)
	remove_child(card)  
	#await  get_tree().create_timer(GameSetting.aBeat*2).timeout
	_align_cards(true)
	
func child_is_held(card):
	if card in cards:
		temporary_leaving_cards.append(card)
		cards.erase(card)
		_align_cards(false)
		
func leave_card(card):
	if card in temporary_leaving_cards:
		temporary_leaving_cards.erase(card)
func _align_cards(align_instant):

	for card in cards:
		if InteractionController.holding(card):
			continue
		if align_instant:
			card.move_to(_get_card_pos(card),0,_get_card_rotation(card))
		else:
			card.move_to(_get_card_pos(card),GameSetting.aBeat,_get_card_rotation(card))

		
func get_n_columns():
	if cards.size() <= n_rows * n_columns:
		return n_columns
	else:
		return ceili( float(cards.size())/ n_rows)
	
func get_start_pos():
	if fixed_span:
		return  global_position
	else:
		return $CollisionShape2D.global_position - $CollisionShape2D.shape.size / 2

func _get_card_pos(card):
	var idx = cards.find(card)
	var w
	var h
	if fixed_span:
		w = GameSetting.card_width * 1.05
		h = GameSetting.card_height *  1.05
	else:
		w = $CollisionShape2D.shape.size.x / get_n_columns()
		h = $CollisionShape2D.shape.size.y / n_rows
		
	var idx_x:int = idx % get_n_columns()
	var idx_y:int = floori(idx / get_n_columns())
	
	var x = idx_x * w
	var y = idx_y * h
	var p = Vector2(GameSetting.card_width / 2, GameSetting.card_height/2)
	if curve:
		
		var r  = _get_card_rotation(card)
		var yy = h/5
		#p.y -=  2*yy * idx / n_columns - yy
		p.y += $CollisionShape2D.shape.size.x * abs(sin(r/4))
		
	return get_start_pos() + Vector2(x,y) + p
	
func _get_card_rotation(card):
	var idx = cards.find(card)
	var r = 0
	if curve:
		var r_max = PI*0.05
		r = 2*r_max * idx / n_columns - r_max
	return r
#func can_add_pack(pack):
	#return pack.num_card + cards.size() <= card_limit
	
func can_draw():
	return 1 + card_num() <= card_limit
		
func get_cards(type:Card.Type) -> Array[Card]:
	var res:Array[Card] = []
	for card in cards:
		if card.type == type:
			res.append(card)
	return res
		
func cleanup():
	var _cards = cards.duplicate()
	for card in _cards:
		cards.erase(card)
		remove_child(card)  
		card.free()
	_align_cards(false)
	temporary_leaving_cards = []
	cards = []
		
func get_size():
	if not fixed_span:
		return $CollisionShape2D.size()
	else:
		var v = Vector2(
			GameSetting.card_width * 1.05 * cards.size()
			,GameSetting.card_height *  1.05
		)
		return v

func random_choice()->Card:
	var map = {}
	for c in cards+temporary_leaving_cards:
		map[c] = 1
	return Util.random_choice(map,GameState.rng)

var _saved_layer = collision_layer
func onoff(flag):
	visible = flag
	# 一時的に物理ヒットさせない
	
	if flag:
		collision_layer = _saved_layer
	else:
		collision_layer = 0
	for card in cards:
		card.onoff(flag)
