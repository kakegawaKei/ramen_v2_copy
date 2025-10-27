extends DraggingArea

var type = CardPlace.Type.TRASH
var target_class = ToppingCard
var cost_text_origin
var locked = false
func _ready():
	#継承先クラスでは super()._ready() すること!!!
	
	EventBus.pointer_hold_item.connect(_on_pointer_hold_item)
	EventBus.pointer_release_item.connect(_on_pointer_release_item)
	EventBus.find_draggable_destination.connect(_on_find_draggable_destination)
	EventBus.remove_draggable_destination.connect(_on_remove_draggable_destination)

	EventBus.stage_ui_setup.connect(_on_stage_ui_setup)
	
func _on_stage_ui_setup():
	cost_text_origin = $cost.text
	$cost.text = cost_text_origin.replace("{x}",str(GameState.stage.get_draw_cost()))
	
func _on_pointer_hold_item(item):
	if is_instance_of(item,target_class): 
		img_activate()
	
func _on_pointer_release_item(item):
	img_deactivate()


func _on_find_draggable_destination(area, draggable):
	if area == self:
		img_focus()
func _on_remove_draggable_destination(area, draggable):
	img_unfocus()

func img_activate():
	$open.visible = true
	$close.visible = false
	$focus.visible = false
	
func img_deactivate():
	$open.visible = false
	$close.visible = true
	$focus.visible = false
	
func img_focus():
	$focus.visible = true
func img_unfocus():
	$focus.visible = false
	


func put_draggable(card, initial_position= global_position):
	card.leave_current_loccation()
	
	GameState.stage.pay_draw_cost()

	await GameState.skill_manager().after_trash(card)
	
	#card.queue_free()
	
	InteractionController.drawcard(InteractionController.DrawTiming.TRASH)
	EventBus.card_trashed.emit()
	$cost.text = cost_text_origin.replace("{x}",str(GameState.stage.get_draw_cost()))

func can_put_draggable(card):
	if locked:
		return false
	if not GameState.stage.can_pay_trash_cost():
		EventBus.send_system_message.emit("CANT_PAY_DRAW_COST", GameSetting.aBeat*4)
		return false
	return true
	
func lock(is_lock):
	locked = is_lock
	
