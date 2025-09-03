extends Node2D

func _ready():
	
	call_deferred("main")
	
	
func main():
	var loader = ToppingLoader.new()
	
	#var topping_data = loader.create_topping_data("t02_junck")
#
	#var card = loader.create_topping_card("t02_junck")
	
	#add_child(card)
	
	var pl = PackLoader.new()
	pl.init()
	
	await get_tree().create_timer(3).timeout
	for i in 9:
		var pack = pl.create_topping_pack("pack01_normal")
		#print(pack)
		$CardPlace.put_draggables(pack.open_pack())
			#print(c)
		await get_tree().create_timer(1).timeout
