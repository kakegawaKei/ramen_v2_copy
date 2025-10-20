extends EventTemplate

	
	
func main():
	
	await say("[nekosan]", "tutorial1_1")
	await say("[nekosan]", "tutorial1_2")
	await say("[nekosan]", "tutorial1_3")
	end()
	

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name
