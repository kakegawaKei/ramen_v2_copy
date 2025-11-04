extends EventTemplate

func main():
	



	var ans = await select(["event_tgd_skip_stage_1_ans1", "event_tgd_skip_stage_1_ans2"])
	$SerifBox.visible = false
	
	if ans == "event_tgd_skip_stage_1_ans2":
		GameState.run.stage_idx = 4
		GameState.run.pack_list = []
		for id in ["p_newness_2","p_taste_2","p_balance_common","p_volume_2", "p_volume_2"]:
			GameState.run.pack_list.append(Loader.pack_loader.create_topping_pack(id))
			
		GameState.run.skill_id_list = {"s_trash_and_bonus":3,"s_firstlook":1}
		GameState.run.stage_colors[3] = "volume"
		
		GameState.run.event_flag["EV_TGD10_SKIP_STAGES"] = 1
	end()
	if ans == "event_tgd_skip_stage_1_ans2":
		GameState.set_state(GameState.State.ON_STAGE)

func show_illust(idx):
	for c in $illust.get_children():
		c.visible = idx == c.name

func select(selectins):
	$SerifBox.cleanup()
	$SerifBox.add_serif("event_tgd_skip_stage_1")
	
	var idx = 0
	for selection in selectins:
		$SerifBox.add_selection("dummy",selection)
		if idx < selectins.size() - 1:
			$SerifBox.add_serif("",true)
		idx += 1
		
	var a = await EventBus.serif_selected
	return a[1]
