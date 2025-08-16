class_name ToppingEffect

var effect_id:String
var scale:int

static var effect_list = ["ef_multiply", "ef_additional_play", "ef_wild"]

static func create(effect_id:String, effect_scale:int) -> ToppingEffect:
	var res = ToppingEffect.new()
	res.effect_id = effect_id
	res.scale = effect_scale
	
	if res.effect_id not in effect_list:
		push_error("no_such_effect:",res.effect_id )
	
	return res


func effect(ramen:Ramen, effect_source:ToppingData):
	match effect_id:
		"ef_multiply":
			ef_multiply(ramen, effect_source)
		"ef_additional_play":
			ef_additional_play(ramen, effect_source)
		"ef_wild":
			pass

func ef_multiply(ramen:Ramen, effect_source:ToppingData):
	
	for t in ramen.toppings:
		if t != effect_source:
			ramen.parts_multiplier[t] *= scale
		else:
			break
	
	
func ef_additional_play(ramen:Ramen, effect_source:ToppingData):
	ramen.topping_limit = 4
