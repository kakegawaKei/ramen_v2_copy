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
	
	for i in range(4):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	$income/Label.visible = true
	await get_tree().create_timer(GameSetting.aBeat).timeout
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$income/vb/tip/val.text = "+JP$" + str(GameState.stage.income)
	$income/vb/tip.visible = true
	
	await get_tree().create_timer(GameSetting.aBeat).timeout
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$income/vb/trash/val.text = "-JP$" + str(GameState.stage.paid_draw_costs)
	$income/vb/trash.visible = true
	
	await get_tree().create_timer(GameSetting.aBeat).timeout
	await get_tree().create_timer(GameSetting.aBeat).timeout
	var delta = GameState.stage.income - GameState.stage.paid_draw_costs
	if  delta >= 0:		
		$income/vb/total/val.text = "+JP$" + str(delta)
	else:
		$income/vb/total/val.text = "-JP$" + str(delta*-1)
	$income/vb/total.visible = true
	
	# REVIEW
	for i in range(4):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	$review.visible = true
	var pos = $review/fci_sample.global_position
	$review/fci_sample.queue_free()
	
	for i in range(2):
		await get_tree().create_timer(GameSetting.aBeat).timeout
	
	for c in GameState.stage.customer_results:
		var ind = cfi.instantiate()
		ind.set_data(c)
		ind.set_review(GameState.stage.customer_results[c].is_cleard)
		$review.add_child(ind)
		ind.global_position = pos
		pos += Vector2(75,0)
		for i in range(2):
			await get_tree().create_timer(GameSetting.aBeat).timeout
	
	
	for i in range(2):
		await get_tree().create_timer(GameSetting.aBeat).timeout

	$next.visible = true	
	_result_shown = true
	collision_layer = saved_layer
	GameSetting.beat_mult = 1.0
	loop_cat()
	return
	
func loop_cat():
	if GameState.stage.is_cleared():
		$neko1.visible = true
		$neko2.visible = false	
		while(get_tree()):
			$neko1.visible = not $neko1.visible
			$neko2.visible = not $neko2.visible	
			await get_tree().create_timer(GameSetting.aBeat*1).timeout
			
	else:		
		$neko3.visible = true
		$neko4.visible = false	
		while(get_tree()):
			$neko3.visible = not $neko3.visible
			$neko4.visible = not $neko4.visible	
			await get_tree().create_timer(GameSetting.aBeat*1).timeout
			

	
	
func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed and _result_shown:
		print_debug("released")
