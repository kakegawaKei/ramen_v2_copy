extends EventTemplate

	
	
func main():
	$nekosan.visible = false
	await say("[SYSTEM MESSAGE]", "tutorial1_1")
	$nekosan.visible = true
	await say("[nekosan]", "tutorial1_2")
	await say("[nekosan]", "tutorial1_3")
	await say("[nekosan]", "tutorial1_4")
	await say("[nekosan]", "tutorial1_5")
	await say("[nekosan]", "tutorial1_6")
	end()
	

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name
