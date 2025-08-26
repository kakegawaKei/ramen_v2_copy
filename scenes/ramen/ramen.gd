class_name Ramen
extends Node2D
#
#var toppings:Array[ToppingData]:
	#get():
		#var res:Array[ToppingData] = []
		#for c in cards:
			#res.append(c.data)
		#return res
#var topping_multiplaiers:Dictionary[ToppingCard, float] = {} 

#var cards:Array[ToppingCard] = []
var applied_toppings = {}

var topping_limit = 3

func _ready():
	call_deferred("initialize")
	
func initialize():
	redraw()
	EventBus.kitchen__update_ramen.emit(self)
	
#func add_topping(topping :ToppingCard):
	#print_debug("add_toping")
	#cards.append(topping)
	#topping_multiplaiers[topping] = 1.0
	#
		#
	#calc_effect()
	#redraw()
	#EventBus.kitchen__update_ramen.emit(self)
	#
	#
	#
#func remove_topping(topping :ToppingCard):
	#print_debug("remove_toping")
	#cards.erase(topping)
	#topping_multiplaiers.erase(topping)
	#calc_effect()
	#
	#redraw()
	#EventBus.kitchen__update_ramen.emit(self)

#func calc_effect():
	#topping_limit = 3
	#pass
	
func redraw():
	#
	#var text = "score = " + str(get_score())
	#$Label.text = text
	pass
		
	
	#
func get_score():
	var score = 0
	for topping in applied_toppings:
		
		score += get_score_of(topping)
	return score
	
func get_score_of(topping:ToppingCard ):
	return  applied_toppings[topping]
	
func apply_topping(topping:ToppingCard):
	if topping in applied_toppings:
		push_error(topping," is aleady applied")
		return
	applied_toppings[topping] =  topping.get_score()
	
	_add_topping_sprite(topping)
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	
	$NumberIndicator.set_number(get_score_of(topping))
	$NumberIndicator.visible = true
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$NumberIndicator.visible = false
	
	
func _add_topping_sprite(topping:ToppingCard):
	var idx = applied_toppings.size()
	var sprite = find_child("toppingSprite"+str(idx))
	
	sprite.texture = topping.data.texture
	sprite.visible=true
	#
#func get_last_color():
	#if toppings.size() == 0:
		#return []
		#
	#return toppings[toppings.size()-1].colors
	#
#func num_toppin():
	#return toppings.size()

func flash():
	$flash.visible = true
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$flash.visible = false
	
func apply_fever_bonus(bonus):
	for topping in applied_toppings:
		applied_toppings[topping] *= bonus
	$NumberIndicator.visible = true
	$NumberIndicator.set_number(bonus,2)
	$NumberIndicator.add_prefix("x")
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$NumberIndicator.visible = false
	# 演出をここに

func open():
	$huta.visible=false
	$huta2.visible=true
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$huta2.visible=false

func show_score():
	
	$NumberIndicator.set_number(get_score())
	$NumberIndicator.visible = true
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$NumberIndicator.visible = false
