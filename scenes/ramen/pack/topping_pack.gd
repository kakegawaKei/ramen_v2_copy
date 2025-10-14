class_name ToppingPack
extends Node

#var num_card = 3
var pack_table #:Dictionary[String,int]
var pack_name
var pack_desc
var pack_id

var _colors
var colors:
	set(x):
		if x in GameSetting.topping_colors:
			_colors = [x]
		else:
			_colors = GameSetting.topping_colors.duplicate()
	get():
		return _colors
#func open_pack()->Array[ToppingCard]:
	#var res:Array[ToppingCard] = []
	#for i in num_card:
		#var topping_id = Util.random_choice(pack_table,GameState.rng)
		#var card = Loader.topping_loader.create_topping_card(topping_id)
		#res.append(card)
		#
	#return res

var price:int	
var rarity

var appear_weight_by_stage_idx = {}
func get_topping_ids() -> Array:
	var res = []
	for topping_id in pack_table:
		for n in pack_table[topping_id]:
			res.append(topping_id)
	return res

func get_weight(stage_idx):
	var w = 0
	for idx in appear_weight_by_stage_idx:
		if idx <=  stage_idx:
			w += appear_weight_by_stage_idx[idx]
	return w
