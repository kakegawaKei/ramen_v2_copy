extends Node

var current_event
func launch_event(event_name, script_name = null):
	print_debug("launch_event ",event_name," ",script_name)
	var ev:Node2D = load("res://scenes/event/scinario/"+event_name+".tscn").instantiate()
	current_event = ev
	if script_name:
		ev.set_script(load("res://scenes/event/scinario/"+script_name+".gd"))
		
	get_tree().get_root().add_child(ev)
	ev.z_index += 2000
	await ev.end_event
	current_event = null
	ev.z_index -= 100
	return
	
	
func trigger_stage_setup_ended(stage_lv):
	if GameSetting.cheat_all_event_off and GameSetting.debug_mode:
		return
	match stage_lv:
		1:
			await launch_event("event_tutorial")
	
func trigger_before_exit_custmer(stage_level,customer_result:CustomerResult, data:CustomerData):
	if GameSetting.cheat_all_event_off and GameSetting.debug_mode:
		return
	if stage_level == 1:
		if data.img_idx == GameSetting.img_idx_yura_glass_on and customer_result.is_cleard:
			await GameState.current_customer.img.surprice()
			await get_tree().create_timer(GameSetting.aBeat*4).timeout
			await launch_event("event_yura","event_yura_01")
			
	if stage_level == GameState.run.yura_days[0] and data.img_idx == GameSetting.img_idx_yura :
		if not customer_result.is_cleard:
			await launch_event("event_yura","event_go1_yura")
			data.protect_for_exit = false
		else:
			await launch_event("event_yura","event_yura_02")
			data.protect_for_exit = false
			
func trigger_after_exit_custmer(stage_level,customer_result:CustomerResult):
	if GameSetting.cheat_all_event_off and GameSetting.debug_mode:
		return
	if stage_level == 1:
		if GameSetting.tutorial_active and GameState.stage.num_served_customer() == 2:
			await launch_event("event_tutorial","event_tutorial_heart")

func trigger_end_stage():
	if GameSetting.cheat_all_event_off and GameSetting.debug_mode:
		return
		


	if GameState.run.is_cleared or GameState.run.is_game_over:
		await launch_event("thank_you_for_playing")

func trigger_start_intermission_just_after():
	if GameState.run.stage_idx == 2:
		await launch_event("event_skip_stasges_for_tgd")
	
func trigger_start_intermission():
	if GameSetting.cheat_all_event_off and GameSetting.debug_mode:
		return
	if GameState.run.stage_idx == 2:
		await launch_event("event_tutorial","event_tutorial_intermission")
		
func cleanup():
	if current_event:
		current_event.queue_free()
