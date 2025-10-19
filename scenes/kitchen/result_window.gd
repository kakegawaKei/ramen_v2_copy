extends Area2D
var _result_shown = false
var cfi = preload("res://scenes/ui/customer_forcast_indiator.tscn")
var saved_layer
func _ready():
	saved_layer = collision_layer
	collision_layer = 0
func pop():
	visible = true
	
	$income/Label.visible = false
	$income/vb/tip.visible = false
	$income/vb/trash.visible = false
	$income/vb/total.visible = false
	$review.visible = false
	
	# INCOME
	
	await get_tree().create_timer(GameSetting.aBeat*4).timeout
	$income/Label.visible = true
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$income/vb/tip/val.text = "+JP$" + str(GameState.stage.income)
	$income/vb/tip.visible = true
	
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$income/vb/trash/val.text = "-JP$" + str(GameState.stage.paid_draw_costs)
	$income/vb/trash.visible = true
	
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	var delta = GameState.stage.income - GameState.stage.paid_draw_costs
	if  delta >= 0:		
		$income/vb/total/val.text = "+JP$" + str(delta)
	else:
		$income/vb/total/val.text = "-JP$" + str(delta*-1)
	$income/vb/total.visible = true
	
	# REVIEW
	await get_tree().create_timer(GameSetting.aBeat*4).timeout
	$review.visible = true
	var pos = $review/fci_sample.global_position
	$review/fci_sample.queue_free()
	
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	
	for c in GameState.stage.customer_results:
		var ind = cfi.instantiate()
		ind.set_data(c)
		ind.set_review(GameState.stage.customer_results[c])
		$review.add_child(ind)
		ind.global_position = pos
		pos += Vector2(75,0)
		await get_tree().create_timer(GameSetting.aBeat*2).timeout
	
	
	await get_tree().create_timer(GameSetting.aBeat*2).timeout

	$next.visible = true	
	_result_shown = true
	collision_layer = saved_layer
	GameSetting.beat_mult = 1.0
	loop_cat()
	return
	
func loop_cat():
	if GameState.stage.is_cleared():
		while(true):
			$neko1.visible = true
			$neko2.visible = false	
			await get_tree().create_timer(GameSetting.aBeat*1).timeout
			
			$neko2.visible = true
			$neko1.visible = false	
			await get_tree().create_timer(GameSetting.aBeat*1).timeout
	else:		
		while(true):
			$neko3.visible = true
			$neko4.visible = false	
			await get_tree().create_timer(GameSetting.aBeat*1).timeout
			
			$neko4.visible = true
			$neko3.visible = false	
			await get_tree().create_timer(GameSetting.aBeat*1).timeout

	
	
func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed and _result_shown:
		print_debug("released")
