extends Node2D

func cook_ramen():
	
	for i in range(1,4):
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		$led.find_child(str(i)).visible = true
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
		

	for i in range(1,4):
		$led.find_child(str(i)).visible = false
	$ramen.visible = true
	door_open(true)
	
	#ramen
	
	
func door_open(is_open):
	$door/c.visible = not is_open
	$door/o.visible = is_open
	
func remove_ramen():
	#$hand.visible = true
	#await get_tree().create_timer(GameSetting.aBeat*1).timeout
	#$hand.visible = false
	$ramen.visible = false
