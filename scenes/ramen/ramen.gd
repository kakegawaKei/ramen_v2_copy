class_name Ramen
extends Node2D

var toppings:Array[ToppingData] = []
var topping_multiplaiers:Dictionary[ToppingData, float] = {} 


var topping_limit = 3

func _ready():
	call_deferred("initialize")
	
func initialize():
	redraw()
	EventBus.kitchen__update_ramen.emit(self)
	
func add_topping(topping :ToppingData):
	print_debug("add_toping")
	toppings.append(topping)
	topping_multiplaiers[topping] = 1.0
	
		
	calc_effect()
	redraw()
	EventBus.kitchen__update_ramen.emit(self)
	
	
	
func remove_topping(topping :ToppingData):
	print_debug("remove_toping")
	toppings.erase(topping)
	topping_multiplaiers.erase(topping)
	calc_effect()
	
	redraw()
	EventBus.kitchen__update_ramen.emit(self)

func calc_effect():
	topping_limit = 3
	pass
	
func redraw():
	#
	#var text = "score = " + str(get_score())
	#$Label.text = text
	pass
		
	
	#
func get_score():
	var score = 0
	for topping in toppings:
		
		score += get_score_of(topping)
	return score
	
func get_score_of(topping:ToppingData ):
	return  topping.score * topping_multiplaiers[topping]
	
func get_last_color():
	if toppings.size() == 0:
		return []
		
	return toppings[toppings.size()-1].colors
	
func num_toppin():
	return toppings.size()
