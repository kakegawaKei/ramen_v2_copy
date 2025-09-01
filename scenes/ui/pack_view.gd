extends Node2D

var pack:ToppingPack

func set_pack(p):
	pack = p
	$Label.text = pack.pack_name
	for id in pack.get_topping_ids():
		var card = Loader.topping_loader.create_topping_card(id)
		var cp = $CardPlace as CardPlace
		cp.add_card(card,null,true)

func _ready():
	set_pack(Loader.pack_loader.create_topping_pack("p_green_basic"))
