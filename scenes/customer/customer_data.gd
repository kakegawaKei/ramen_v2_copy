class_name CustomerData

var colors = []
var target_score = 0
var reward_fever_point = 1

func init():
	var tb = {}
	for c in GameSetting.topping_colors:
		tb[c] = 10
	colors = [Util.random_choice(tb,GameState.rng)]
	target_score = [Util.random_choice({5:10,6:20,7:10},GameState.rng)]
	
	
	
