class_name ToppingData

var topping_id:String
var topping_name:String
var prefix:String
var short_name:String

var texture:Texture2D

var score:int= 0
		
var colors:Array = []:
	set(arr):
		colors = arr
	get:
		return colors.duplicate()

var category: String
var rarity

var topping_effects:Array[ToppingEffect] = []

func add_topping_effect(ef):
	topping_effects.append(ef)
	ef.colors = colors
