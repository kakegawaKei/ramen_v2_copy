extends Node2D


func _ready():
	#
	#デバッグコード
	print("setup")
	var run = Run.new()
	GameState.set_run(run)
	run.init()
	run.add_cash(10000)
	#ここまで
	
	GameState.set_state(GameState.State.INTERMISSION)
	InteractionController.set_state(InteractionController.State.INTERMISSION)
	init()
	
	EventBus.try_to_buy.connect(_on_try_to_buy)
	
	
func init():
	
	init_shop()
	GameState.skill_manager().init()

func init_shop():
	
	
	var idx = 1
	for pack_on_sale in GameState.run.pick_pack_for_shop(3):
		var pack_view = load("res://scenes/ui/pack_view.tscn").instantiate()
		$shop_windows/shop.find_child("pack"+str(idx)).add_child(pack_view)
		pack_view.set_pack(Loader.pack_loader.create_topping_pack(pack_on_sale))
		idx += 1
		pack_view.mode = PackView.Mode.BUY
		
	idx = 1
	for skill_id in GameState.run.pick_skill_for_shop(3):
		var s = Loader.skill_loader.create_skill(skill_id)
		$shop_windows/shop.find_child("skill"+str(idx)).add_child(s)
		s.mode = Skill.Mode.BUY
		idx += 1
		
	
		

func _on_try_to_buy(item):
	if item is PackView:
		$PackSwapWindow.open()
		$PackSwapWindow.set_pack(item)
	if item is Skill:
		GameState.run.add_skill(item.skill_id)
		GameState.run.add_cash(-item.selling_price())
	if item is SkillUpdateButton:
		GameState.run.update_skill(item.skill.skill_id)
		GameState.run.add_cash(-item.selling_price())
		
func remove_holding_pack_view(pack_view_source):
	for idx in range(1,4):
		$shop_windows/shop.find_child("pack"+str(idx)).remove_child(pack_view_source)
	
