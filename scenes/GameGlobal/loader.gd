extends Node
var topping_loader:ToppingLoader
var pack_loader:PackLoader
var skill_loader:SkillLoader

func _ready():
	topping_loader = ToppingLoader.new()
	topping_loader.init()

	pack_loader = PackLoader.new()
	pack_loader.init()

	skill_loader = SkillLoader.new()
	skill_loader.init()
