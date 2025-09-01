class_name ToppingPack
extends Node

#var num_card = 3
var pack_table #:Dictionary[String,int]
var pack_name
var pack_id
#func open_pack()->Array[ToppingCard]:
	#var res:Array[ToppingCard] = []
	#for i in num_card:
		#var topping_id = Util.random_choice(pack_table,GameState.rng)
		#var card = Loader.topping_loader.create_topping_card(topping_id)
		#res.append(card)
		#
	#return res

func get_topping_ids() -> Array:
	var res = []
	for topping_id in pack_table:
		for n in pack_table[topping_id]:
			res.append(topping_id)
	return res
