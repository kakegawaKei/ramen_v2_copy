class_name Run


var cash = 100
var pack_list:Array[ToppingPack] = []
var num_initial_hand = 7

func add_cash(v):
	cash += v
	print(v)

func init():
	
	for id in ["p_green_basic","p_blue_basic","p_red_basic","p_balance_rare","p_balance_common"]:
		pack_list.append(Loader.pack_loader.create_topping_pack(id))

func make_deck_card_list() -> Array[String]:
	var res:Array[String] = []
	for p in pack_list:
		
		res.append_array(p.get_topping_ids())
	return res

func get_num_play():
	return 3
