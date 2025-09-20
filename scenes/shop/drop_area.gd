extends DraggingArea


func put_draggable(item:SellingItem, initial_position= global_position):
	if not get_parent().pack:
		return
		
	GameState.run.replace_pack(get_parent().pack.pack, item.pack)
	GameState.run.add_cash(-get_parent().pack.selling_price())
	
	get_parent().pack.queue_free()
	get_parent().close()
	pass
	
func remove_draggable(item:SellingItem):
	
	pass 
	
func can_put_draggable(item:SellingItem):
	if item is PackView:
		item = item as PackView
		#print(item.mode == PackView.Mode.DROP)
		return item.mode == PackView.Mode.DROP
				
	if item.selling_price() > GameState.run.cash:
		print_debug("lack of money")
		return false
	return true

func buy_item():
	pass

func _ready():
	
	EventBus.find_draggable_destination.connect(_on_find_draggable_destination)
	EventBus.remove_draggable_destination.connect(_on_remove_draggable_destination)
		
func _on_find_draggable_destination(area, draggable):
	print_debug("_on_find_draggable_destination")
	if area != self:
		return

func _on_remove_draggable_destination(area, draggable):
	if area != self:
		return
