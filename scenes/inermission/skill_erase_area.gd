extends DraggingArea


var fee_orig_text
func _ready():
	
	
	EventBus.pointer_hold_item.connect(_on_pointer_hold_item)
	EventBus.pointer_release_item.connect(_on_pointer_release_item)
	EventBus.find_draggable_destination.connect(_on_find_draggable_destination)
	EventBus.remove_draggable_destination.connect(_on_remove_draggable_destination)
	fee_orig_text = $fee.text
	$fee.visible = false

func put_draggable(item:SellingItem, initial_position= global_position):
	item.leave_current_loccation()
	
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	var x = 30
	for i in range(8):
		self.global_position += Vector2(x,0)
		x = -x
		await get_tree().create_timer(GameSetting.aBeat/8).timeout
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
		
	GameState.run.remove_skill(item.skill_id)
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	GameState.run.add_cash(-item.get_skill_remove_fee())
	
	pass
	
func remove_draggable(item:SellingItem):
	
	pass 
	
func can_put_draggable(item:SellingItem,show_message=true):
	if is_fit_item(item):
		return item.skill_remove_fee <= GameState.run.cash
		
	return false
func is_fit_item(item):
	if item is Skill:
		item = item as Skill
		#print(item.mode == PackView.Mode.DROP)
		return item.mode == Skill.Mode.UPDATE
		
	return false



func buy_item():
	pass

		
# User guidance
func _on_pointer_hold_item(item):
	if is_instance_of(item,SellingItem): 
		if(is_fit_item(item)):
			img_activate(item)
	
func _on_pointer_release_item(item):
	img_deactivate()


func _on_find_draggable_destination(area, draggable):
	if area == self:
		img_focus()
func _on_remove_draggable_destination(area, draggable):
	img_unfocus()

func img_activate(draggable):
	$normal.visible = false
	$activated.visible = true
	$focused.visible = false
	$fee.text = fee_orig_text.replace("{x}",str(draggable.skill_remove_fee))
	
func img_deactivate():
	$normal.visible = true
	$activated.visible = false
	$focused.visible = false
	$fee.text = ""
	
func img_focus():
	$normal.visible = false
	$activated.visible = false
	$focused.visible = true
	
func img_unfocus():
	if $focused.visible:
		$normal.visible = false
		$activated.visible = true
		$focused.visible = false
