extends Node
var topping_loader:ToppingLoader

func _ready():
	topping_loader = ToppingLoader.new()
	topping_loader.init()
