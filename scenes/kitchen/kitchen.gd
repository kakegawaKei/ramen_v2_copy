extends Node2D

var ramen:Ramen


	
func set_ramen(r:Ramen):
	ramen = r
	
	#ramen.get_parent().remove_child(ramen)        # aからbを外す
	$ramen_position.add_child(ramen)  
	ramen.global_position = $ramen_position.global_position
