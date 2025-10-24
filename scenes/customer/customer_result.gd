extends RefCounted
class_name CustomerResult

var is_cleard
var score
var target_score
var tip
var ramen_mult
var toppings

#var num_redo
#var num_trash 

func create_savedata():
	var customer_result = {}
	customer_result["is_cleard"] = is_cleard
	customer_result["score"] = score
	customer_result["target_score"] = target_score
	customer_result["tip"] = tip
	customer_result["ramen_mult"] = ramen_mult
	customer_result["toppings"] = toppings
	#customer_result["num_redo"] = num_redo
	#customer_result["num_trash"] = num_trash
	return customer_result
