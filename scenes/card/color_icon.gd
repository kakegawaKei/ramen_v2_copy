extends Node2D

var _colors
var colors:
	set(cs):
		
		for c in GameSetting.topping_colors:
			find_child(c).visible = false
		$all.visible = false
		
	
		_colors = cs
		print(cs, cs.size())
		if cs.size()==1:
			print(cs[0])
			find_child(cs[0]).visible = true
		elif cs.size()>1:
			$all.visible = true
