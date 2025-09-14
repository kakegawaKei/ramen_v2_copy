class_name ToppingEffect

var effect_id:String
var scale:int
var duration
var colors = []

static var effect_list = ["ef_multiply", "ef_additional_play", "ef_wild"]

static func create(effect_id:String, effect_scale:int, duration:int) -> ToppingEffect:
	var res = ToppingEffect.new()
	res.effect_id = effect_id
	res.scale = effect_scale
	res.duration = duration
	
	if res.effect_id not in effect_list:
		push_error("no_such_effect:",res.effect_id )
	
	return res

#
#func effect(play_area:PlayArea, effect_source:ToppingCard):
	#match effect_id:
		#"ef_multiply":
			#ef_multiply(play_area, effect_source)
		#"ef_additional_play":
			#ef_additional_play(play_area, effect_source)
		#"ef_wild":
			#pass

func apply_effect_to_ramen(ramen:Ramen):
	match effect_id:
		"ef_additional_play":
			ramen.add_topping_limit(scale)
		"ef_change_next_coulor":
			pass #未実装
	
	
func apply_effect_to_card(card:ToppingCard):
	if duration <= 0: return
	
	match effect_id:
		"ef_multiply":
			card.mult_score_mult(scale)
	
	duration -= 1
	
	
	
func ef_additional_play(play_area:PlayArea, effect_source:ToppingCard):
	play_area.num_additional_play = 1
