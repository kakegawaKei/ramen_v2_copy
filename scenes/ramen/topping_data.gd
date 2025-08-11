class_name ToppingData

var score:int= 0:
	set(v):
		score = v
	get:
		return score
		
var colors:Array = []:
	set(arr):
		colors = arr
	get:
		return colors.duplicate()
