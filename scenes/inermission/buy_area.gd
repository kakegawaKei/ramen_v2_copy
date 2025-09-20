extends DraggingArea


func put_draggable(item:SellingItem, initial_position= global_position):
	print_debug(item.get_id())
	EventBus.try_to_buy.emit(item)
	pass
	
func remove_draggable(item:SellingItem):
	
	pass 
	
func can_put_draggable(item:SellingItem):
	if item is PackView:
		item = item as PackView
		if item.selling_price() > GameState.run.cash:
			print_debug("lack of money")
			return
		return item.mode == PackView.Mode.BUY
				
	if item is Skill:
		if item.selling_price() > GameState.run.cash:
			print_debug("lack of money")
			return false
		if not GameState.run.skill_addable(item.skill_id):
			print_debug("cant buy")
			return false
		return item.mode == Skill.Mode.BUY

func buy_item():
	pass
