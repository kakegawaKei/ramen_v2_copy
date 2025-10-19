extends Node2D

func _ready():
	call_deferred("main")
	
	
func main():
	InteractionController.set_state(InteractionController.State.EVENT)
	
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
	await say("[yura]", "e1_yura5")
	
	show_illust("02")
	await say("[yura]", "e1_yura6")
	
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
	
func say(speaker,serif):
	$SerifBox.add_serif(speaker)
	$SerifBox.add_serif(serif,true)
	await EventBus.click_for_event

func select(selectins):
	$SerifBox.add_serif("[you]")
	for selection in selectins:
		$SerifBox.add_selection("dummy",selection)
		
	var a = await EventBus.serif_selected
	return a[1]

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name
