class_name ToppingPack
extends Node

var num_card = 3
var pack_table #:Dictionary[String,int]

func open_pack()->Array[ToppingCard]:
	var res:Array[ToppingCard] = []
	for i in num_card:
		var topping_id = get_random_id()
		var card = Loader.topping_loader.create_topping_card(topping_id)
		res.append(card)
		
	return res

func get_random_id():
	var total_weight = 0
	
	for key in pack_table:
		total_weight += pack_table[key]
	
	var rnd = GameState.rng.randi_range(0,total_weight-1)

	var last_key
	for key in pack_table:
		rnd -= pack_table[key]
		if rnd <= 0:
			return key
		last_key = key
	return last_key # 念のため
