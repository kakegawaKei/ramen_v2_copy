extends DraggingArea

var lock = false

func _ready():
	
	
	EventBus.pointer_hold_item.connect(_on_pointer_hold_item)
	EventBus.pointer_release_item.connect(_on_pointer_release_item)
	EventBus.find_draggable_destination.connect(_on_find_draggable_destination)
	EventBus.remove_draggable_destination.connect(_on_remove_draggable_destination)

func put_draggable(item:SellingItem, initial_position= global_position):
	if not get_parent().pack_view:
		return
	if lock:
		return
	
	item.leave_current_loccation()
	
	lock = true
	get_parent().lock()
	$/root/Intermission.remove_holding_pack_view(get_parent().pack_view_source)
	
	InteractionController.set_state(InteractionController.State.BUYING_EFFECT)
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	var price = get_parent().pack_view.selling_price()
	GameState.run.add_cash(-price)
	var x = 30
	for i in range(8):
		self.global_position += Vector2(x,0)
		x = -x
		await get_tree().create_timer(GameSetting.aBeat/8).timeout
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
		
	GameState.run.replace_pack(get_parent().pack_view.pack, item.pack, get_parent().find_pack_view_idx(item))
	
	get_parent().deck_update()
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	await get_tree().create_timer(GameSetting.aBeat*4).timeout
	get_parent().close()
	lock = false
	#get_parent().pack.queue_free()
	InteractionController.set_state(InteractionController.State.INTERMISSION)
	
func remove_draggable(item:SellingItem):
	
	pass 
	
func can_put_draggable(item:SellingItem,show_message=true):
	if lock:
		return false
	if item is PackView:
		item = item as PackView
		#print(item.mode == PackView.Mode.DROP)
		return item.mode == PackView.Mode.DROP
				
	return false

func buy_item():
	pass

		
# User guidance
func _on_pointer_hold_item(item):
	if is_instance_of(item,SellingItem): 
		if(can_put_draggable(item,false)):
			img_activate()
	
func _on_pointer_release_item(item):
	img_deactivate()


func _on_find_draggable_destination(area, draggable):
	if area == self:
		img_focus()
func _on_remove_draggable_destination(area, draggable):
	img_unfocus()

func img_activate():
	$normal.visible = false
	$activated.visible = true
	$focused.visible = false
	
func img_deactivate():
	$normal.visible = true
	$activated.visible = false
	$focused.visible = false
	
func img_focus():
	$normal.visible = false
	$activated.visible = false
	$focused.visible = true
	
func img_unfocus():
	if $focused.visible:
		$normal.visible = false
		$activated.visible = true
		$focused.visible = false
