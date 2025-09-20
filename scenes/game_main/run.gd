class_name Run


var cash = 100
var pack_list:Array[ToppingPack] = []
var skill_id_list = {"s_good_stuff":1}


func add_cash(v):
	cash += v
	EventBus.cash_update.emit(v)

func init():
	
	for id in ["p_newness_1","p_taste_1","p_volume_1","p_balance_common","p_balance_common"]:
		pack_list.append(Loader.pack_loader.create_topping_pack(id))

func make_deck_card_list() -> Array[String]:
	var res:Array[String] = []
	for p in pack_list:
		
		res.append_array(p.get_topping_ids())
	return res

func get_num_play():
	return 3

func replace_pack(new_pack, old_pack):
	var idx = 0
	for p in  pack_list:
		p.pack_id == old_pack.pack_id
		break
		idx += 1
	if idx >= pack_list.size():
		push_error("no such pack in deck,", old_pack.pack_id)
		return
	pack_list.pop_at(idx)
	pack_list.append(new_pack)

func add_skill(skill_id,initial_lv = 1):
	skill_id_list[skill_id] = initial_lv
	EventBus.skill_added.emit(skill_id)
	
func skill_addable(skill_id):
	if skill_id in skill_id_list:
		return false
	if skill_id_list.size() >=  6:
		return false
	return true
	
	

func remove_skill(skill_id):
	skill_id_list.erase(skill_id)
	EventBus.skill_removed.emit(skill_id)
