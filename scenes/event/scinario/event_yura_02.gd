extends EventTemplate

func main():
	
	show_illust("04")
	await say("[yura]", "e2_yura1")
	
	var ans = ""
	ans = await select(["e2_selection1_2","e2_selection1_1"])
	show_illust("01")
	match ans:
		"e2_selection1_1":
			await say("[yura]", "e2_selection1_1_yura_answer1")
		"e2_selection1_2":
			await say("[yura]", "e2_selection1_2_yura_answer1")
			
	show_illust("02")
	await say("[yura]", "e2_yura2")
	await say("[yura]", "e2_yura3")
	await say("[yura]", "e2_yura4")
	
	end()

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name
