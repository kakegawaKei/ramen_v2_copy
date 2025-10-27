extends DraggingArea

func _ready():
	
	EventBus.pointer_hold_item.connect(_on_pointer_hold_item)
	EventBus.pointer_release_item.connect(_on_pointer_release_item)
	EventBus.find_draggable_destination.connect(_on_find_draggable_destination)
	EventBus.remove_draggable_destination.connect(_on_remove_draggable_destination)

func put_draggable(item:SellingItem, initial_position= global_position):
	print_debug(item.get_id())
	
	if is_instance_of( item,PackView):
		item.back_to_origin()

	if item is Skill:
		item.leave_current_loccation()
	
	EventBus.try_to_buy.emit(item)
	
func remove_draggable(item:SellingItem):
	
	pass 
	
func can_put_draggable(item:SellingItem,message = true):
	if not is_fit_item(item):
		return false
	if item is PackView:
		item = item as PackView
		if item.selling_price() > GameState.run.cash:
			if message:
				print_debug("lack of money")
			return false
				
	if item is Skill:
		if item.selling_price() > GameState.run.cash:
			if message:
				print_debug("lack of money")
			return false
		if not GameState.run.skill_addable(item.skill_id):
			if message:
				print_debug("cant buy")
			return false
	return true
	
func is_fit_item(item):
	if item is PackView:
		return item.mode == PackView.Mode.BUY
	if item is Skill:
		item = item as Skill
		return item.mode == Skill.Mode.BUY
		
	return false
	
func buy_item():
	pass

# User guidance
func _on_pointer_hold_item(item):
	if is_instance_of(item,SellingItem): 
		if(is_fit_item(item)):
			img_activate()
	
func _on_pointer_release_item(item):
	img_deactivate()


func _on_find_draggable_destination(area, draggable):
	if area == self:
		img_focus()
func _on_remove_draggable_destination(area, draggable):
	img_unfocus()

func img_activate():
	visible = true
	$focused.visible = false
	
func img_deactivate():
	visible = false
	$focused.visible = false
	
func img_focus():
	$focused.visible = true
	
func img_unfocus():
	$focused.visible = false
