extends EventTemplate

	
	
func main():
	$nekosan.visible = true
	await say("[nekosan]", "tutorial1_10")
	await say("[nekosan]", "tutorial1_11")
	$SerifBox.visible = false
	await throw_heart()
	end()
	

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name

func throw_heart():
	$nekosan/arm/normal.visible = false
	$nekosan/arm/throw_heart1.visible = true
	await get_tree().create_timer(GameSetting.aBeat).timeout
	EventBus.fly_to.emit($nekosan/arm/throw_heart1/heart,"review",GameSetting.aBeat)
	$nekosan/arm/throw_heart1.visible = false
	$nekosan/arm/throw_heart2.visible = true
	await get_tree().create_timer(GameSetting.aBeat).timeout
	$nekosan.visible = false
	await get_tree().create_timer(GameSetting.aBeat).timeout
	var num =GameState.stage.fever_lv_th - GameState.stage.fever_lv
	await GameState.stage.add_fever_lv(num)
	await get_tree().create_timer(GameSetting.aBeat).timeout
	await get_tree().create_timer(GameSetting.aBeat).timeout
	await get_tree().get_first_node_in_group("tutorior_manager").tutorior_fever()

	return
	
