extends Node


func launch_event(event_name):
	var ev = load("res://scenes/event/scinario/"+event_name+".tscn").instantiate()
	get_tree().get_root().add_child(ev)
	ev.z_index += 2000
	await wait_for_event_ending(ev)
	return
	
func wait_for_event_ending(node):
	while true:
		var n = await get_tree().node_removed
		
		if n == node:
			return
	
func trigger_stage_setup_ended(stage_lv):
	match stage_lv:
		1:
			await launch_event("event_tutorial")
	
func trigger_before_exit_custmer(stage_level,img_idx):
	match stage_level:
		1:
			if img_idx == GameSetting.img_idx_yura_glass_on:
				await GameState.current_customer.img.surprice()
				await get_tree().create_timer(GameSetting.aBeat*4).timeout
				await launch_event("event_01")
