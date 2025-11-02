extends EventTemplate

func main():
	
	show_illust("02")
	await say("[yura]", "e1_yura1")
	await say("[yura]", "e1_yura2")
	
	show_illust("01")
	await say("[yura]", "e1_yura3")
	
	var ans = ""
	ans = await select(["e1_selection1_1", "e1_selection1_2"])
	match ans:
		"e1_selection1_1":
			await say("[yura]", "e1_selection1_1_yura_answer")
		"e1_selection1_2":
			await say("[yura]", "e1_selection1_2_yura_answer")
			
	await say("[yura]", "e1_yura4")
	show_illust("02")
	await say("[yura]", "e1_yura5")
	
	#await say("[yura]", "e1_yura6")
	
	ans = await select(["e1_selection2_1", "e1_selection2_2"])
	match ans:
		"e1_selection2_1":
			show_illust("01")
			await say("[yura]", "e1_selection2_1_yura_answer1")
			await say("[yura]", "e1_selection2_1_yura_answer2")
		"e1_selection2_2":
			show_illust("01")
			await say("[yura]", "e1_selection2_2_yura_answer1")
			await say("[yura]", "e1_selection2_2_yura_answer2")

	await say("[yura]", "e1_yura7")
	await say("[yura]", "e1_yura8")
	
	show_illust("02")
	await say("[yura]", "e1_yura9")
	
	show_illust("03")
	await say("[yura]", "e1_yura10")
	await say("[yura]", "e1_yura11")
	end()

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name
