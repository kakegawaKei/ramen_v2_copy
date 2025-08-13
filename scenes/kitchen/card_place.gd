extends Area2D

@export var n_rows = 2
@export var n_columns = 6
@export var card_limit = 12


var cards: Array[ToppingCard] = []

func add_card(card:ToppingCard):
	if cards.size() >= card_limit:
		push_error(self,"Hits card limitation ",card_limit)
	
	var idx_x:int = cards.size() % n_columns
	var idx_y:int = floori(cards.size() / n_columns)
	
	var w = $CollisionShape2D.shape.size.x / n_columns
	var h = $CollisionShape2D.shape.size.y / n_rows
	
	var x = idx_x * w
	var y = idx_y * h
	
	cards.append(card)
	
	#card.get_parent().remove_child(card)        # aからbを外す
	add_child(card)  
	
	card.global_position = global_position + Vector2(x,y)
