extends Node
var topping_loader:ToppingLoader
var pack_loader:PackLoader

func _ready():
	topping_loader = ToppingLoader.new()
	topping_loader.init()

	pack_loader = PackLoader.new()
	pack_loader.init()
