extends EventTemplate

	
	
func main():
	$SerifBox.visible = false
	$nekosan.visible = false
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$SerifBox.visible = true
	await say("[SYSTEM MESSAGE]", "tutorial1_1")
	$nekosan.visible = true
	await say("[nekosan]", "tutorial2_01")
	await say("[nekosan]", "tutorial2_02")
	await say("[nekosan]", "tutorial2_03")
	await say("[nekosan]", "tutorial2_04")
	$nekosan/face/normal.visible = false
	$nekosan/face/money.visible = true
	await say("[nekosan]", "tutorial2_05")
	$nekosan.visible = false
	end()
	

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name
