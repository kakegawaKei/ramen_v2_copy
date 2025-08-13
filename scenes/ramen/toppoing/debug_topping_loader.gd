extends Node2D

func _ready():
	
	var loader = ToppingLoader.new()
	
	#var topping_data = loader.create_topping_data("t02_junck")
#
	#var card = loader.create_topping_card("t02_junck")
	
	#add_child(card)
	
	var pl = PackLoader.new()
	pl.init()
	
	for i in 4:
		var pack = pl.create_topping_pack("pack01_normal")
		for c in pack.open_pack():
			$CardPlace.add_card(c)
			#print(c)
