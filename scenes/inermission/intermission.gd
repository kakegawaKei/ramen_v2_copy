extends Node2D


func _ready():
	GameState.set_state(GameState.State.INTERMISSION)
	InteractionController.set_state(InteractionController.State.INTERMISSION)
	init()
	
	
func init():
	
	init_shop()


func init_shop():
	
	
	var idx = 1
	for pack_on_sale in ["p_green_basic", "p_green_basic", "p_green_basic"]:
		var pack_view = load("res://scenes/ui/pack_view.tscn").instantiate()
		$shop.find_child("pack"+str(idx)).add_child(pack_view)
		pack_view.set_pack(Loader.pack_loader.create_topping_pack(pack_on_sale))
		idx += 1
	
