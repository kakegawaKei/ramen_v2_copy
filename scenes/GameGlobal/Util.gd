class_name Util

static func random_choice(item_and_weight:Dictionary, rng):
	var total_weight = 0
	
	for item in item_and_weight:
		total_weight += item_and_weight[item]
	var rnd = rng.randi_range(0,total_weight-1)
	
	var last_key
	for key in item_and_weight:
		rnd -= item_and_weight[key]
		if rnd <= 0:
			return key
		last_key = key
	return last_key # 念のため

	
