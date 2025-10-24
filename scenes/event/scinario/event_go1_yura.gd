extends EventTemplate

func main():
	


	show_illust("01")
	await say("[yura]", "e_go1_yura_1")
	await say("[yura]", "e_go1_yura_2")
	await say("[yura]", "e_go1_yura_3")
	
	end()

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name
