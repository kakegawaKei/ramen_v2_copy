extends Label

func _ready():
	EventBus.connect("kitchen__select_topping", _on_kitchen__select_topping)
	

func _on_kitchen__select_topping(data:ToppingData):
	pass
	
