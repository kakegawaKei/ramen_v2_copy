extends Node2D

var _rarity
var rarity:
	set(r):
		rarity = r
		for i in [1,2,3,4,5]:
			find_child(str(i)).visible = i == rarity
		
