class_name Ramen
extends Node2D

var toppings:Array[ToppingData] = []
var colors_mult =  {}
var colors_score =  {}

func _ready():
	for c in GameSetting.topping_colors:
		colors_mult[c] = 0
		colors_score[c] = 0
	call_deferred("redraw")
	
func add_topping(topping :ToppingData):
	print_debug("add_toping")
	toppings.append(topping)
	
	for c in topping.colors:
		colors_mult[c] += 1
		colors_score[c] += topping.score
	redraw()
	
	
	
func remove_topping(topping :ToppingData):
	print_debug("remove_toping")
	toppings.erase(topping)
	
	for c in topping.colors:
		colors_mult[c] -= 1
		colors_score[c] -= topping.score
	redraw()

func redraw():
	$Label.text
	$Label.text = ""
	var text = "color/score/mult\n"
	for c in GameSetting.topping_colors:
		text += c + "/" + str(colors_score[c]) + "/" + str(colors_mult[c]) + "\n"
		
	$Label.text = text
		
	
	
