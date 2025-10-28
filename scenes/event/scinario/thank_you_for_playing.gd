extends EventTemplate

	
	
func main():
	# debug
	if GameSetting.debug_mode == true and not GameState.run:
		
		var run = Run.new()
		GameState.set_run(run)
		run.init()
		run.timestamp_str = Util.get_timestamp_str()
		
	var uid = GameState.run.timestamp_str.substr(8,4)
	$user_id.text  = "あなたのアンケートIDは\n"+uid+"　です"
	
	$ColorRect.gui_input.connect(_on_gui_input)
	await get_tree().create_timer(3).timeout
	
	$click.visible = true
	$click.text = ">>  click  <<"
	await get_tree().create_timer(GameSetting.aBeat/8).timeout
	$click.text = ">> click <<"
	await get_tree().create_timer(GameSetting.aBeat/8).timeout
	$click.text = ">>click<<"
	
	await EventBus.click_for_event
	
	end()
	

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		print_debug("srif box clicked")
		EventBus.click_for_event.emit()
