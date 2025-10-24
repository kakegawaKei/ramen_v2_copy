class_name Util

static var basic_rng =  RandomNumberGenerator.new()

static func random_choice(item_and_weight:Dictionary, rng=null):
	var total_weight = 0
	if not rng:
		rng = basic_rng
		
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

	

static func random_choice_array(items:Array, rng=null):
	var d = {}
	for i in items:
		d[i] = 10
	#print(d)
	return random_choice(d,rng)


static func shuffle(_array, rng, n = 100):
	var array = _array.duplicate()
	
	for i in n:
		var x = rng.randi_range(0,_array.size()-1)
		var y = rng.randi_range(0,_array.size()-1)
		var tmp = array[x]
		array[x] = array[y]
		array[y] = tmp
		
	return array
		
static func get_timestamp_str():
	var dt := Time.get_datetime_dict_from_system()
	return "%04d%02d%02d%02d%02d%02d" % [dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second]
