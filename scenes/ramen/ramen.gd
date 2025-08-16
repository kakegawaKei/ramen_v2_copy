class_name Ramen
extends Node2D

var toppings:Array[ToppingData] = []
var topping_multiplaiers:Dictionary[ToppingData, float] = {} 

var colors_mult =  {}
var colors_score =  {}
var topping_limit = 3

func _ready():
	for c in GameSetting.topping_colors:
		colors_mult[c] = 0
		colors_score[c] = 0
	call_deferred("redraw")
	
func add_topping(topping :ToppingData):
	print_debug("add_toping")
	toppings.append(topping)
	topping_multiplaiers[topping] = 1.0
	
	for c in topping.colors:
		colors_mult[c] += 1
		colors_score[c] += topping.score
		
	calc_effect()
	redraw()
	
	
	
func remove_topping(topping :ToppingData):
	print_debug("remove_toping")
	toppings.erase(topping)
	topping_multiplaiers.erase(topping)
	calc_effect()
	
	for c in topping.colors:
		colors_mult[c] -= 1
		colors_score[c] -= topping.score
	redraw()

func calc_effect():
	topping_limit = 3
	pass
	
func redraw():
	$Label.text
	$Label.text = ""
	var text = "color/score/mult\n"
	for c in GameSetting.topping_colors:
		text += c + "/" + str(colors_score[c]) + "/" + str(colors_mult[c]) + "\n"
		
	$Label.text = text
		
	
	
func get_last_color():
	if toppings.size() == 0:
		return GameSetting.topping_colors[0]
		
	return toppings[toppings.size()-1].colors[0]
