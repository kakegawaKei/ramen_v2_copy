extends Node2D

var ramen:Ramen


func get_ramen() -> Ramen:
	return ramen
	
func set_ramen(r:Ramen):
	ramen = r
	
	#ramen.get_parent().remove_child(ramen)        # aからbを外す
	add_child(ramen)  
	ramen.global_position = $ramen_position.global_position
