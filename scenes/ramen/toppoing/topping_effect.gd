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


func effect(play_area:PlayArea, effect_source:ToppingCard):
	match effect_id:
		"ef_multiply":
			ef_multiply(play_area, effect_source)
		"ef_additional_play":
			ef_additional_play(play_area, effect_source)
		"ef_wild":
			pass

func ef_multiply(play_area:PlayArea, effect_source:ToppingCard):
	
	for t in play_area.get_toppings():
		if t != effect_source:
			t.set_score_mult(scale)
		else:
			break
	pass
	
	
func ef_additional_play(play_area:PlayArea, effect_source:ToppingCard):
	play_area.num_additional_play = 1
