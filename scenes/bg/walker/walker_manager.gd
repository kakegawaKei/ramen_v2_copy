extends Node2D

var readied_walkers = []
var acting_walkers = []

func _ready():
	call_deferred("loop")
	call_deferred("loop_car")
	readied_walkers = [$walker]#,$walker2,$walker3]
	
func loop():
	var next_timing = randi_range(2,4)
	var counter = 0
	var dir_arr = [true,true,false,false]
	var idx = 0
	dir_arr = shuffle(dir_arr)
	
	while get_tree():
		await get_tree().create_timer(GameSetting.aBeat*1).timeout

		salvage_walkers()
		
		if counter >= next_timing and readied_walkers.size() > 0:
			launch_walker(dir_arr[idx])
			counter = 0
			next_timing = randi_range(8,16)
			idx += 1
			if idx >= dir_arr.size():
				idx = 0
				dir_arr = shuffle(dir_arr)
			
		counter+= 1
			#
			#
	#while true:
		#
		#await get_tree().create_timer(GameSetting.aBeat*1).timeout
#
		#salvage_walkers()
		#if readied_walkers.size() == 0:
			#continue
		#
		#if randf() < 0.06:
			#launch_walker()
			#
		
			
func launch_walker(dir_left):
	print_debug(launch_walker)
	var walker = readied_walkers.pop_back()
	acting_walkers.append(walker)
	
	walker.dir_left = dir_left
	if dir_left:
		walker.position = $spR.position
	else:
		walker.position = $spL.position

	var rx = randf() * 60 - 30		
	var ry = acting_walkers.size()%3 * 30 - 30 
	walker.global_position += Vector2(rx,ry)
	walker.z_index =  acting_walkers.size()%3
	walker.loop()

func salvage_walkers():
	var tmp = []
	for w in acting_walkers:
		if not w.is_walking:
			tmp.append(w)
	
	for w in tmp:
		acting_walkers.erase(w)
		readied_walkers.append(w)


func shuffle(arr):
	
	for i in 10:
		var x = randi_range(0,arr.size()-1)
		var y = randi_range(0,arr.size()-1)
		_swap(arr,x,y)
		
	return arr
	
func _swap(arr,x,y):
	var tmp = arr[x]
	arr[x] = arr[y]
	arr[y] = tmp
	
	
func loop_car():
	var next_timing = randi_range(15,30)
	var counter = 0
	var dir_arr = [true,true,false,false]
	
	var orig  = $car.global_position
			
	dir_arr = shuffle(dir_arr)
	var dir_idx = 0
	while get_tree():
		await get_tree().create_timer(GameSetting.aBeat*1).timeout

		if counter >= next_timing :
			print_debug("launch_car")
			var tween = create_tween()
			
			if dir_arr[dir_idx]:
				#左向き
				await tween.tween_property($car, "global_position", orig - Vector2(1920*2,0), GameSetting.aBeat*3).finished
			else:
				$car.global_position -= Vector2(1920*2,0)
				await tween.tween_property($car, "global_position", orig , GameSetting.aBeat*3).finished
				
			if not get_tree():
				break
			$car.global_position = orig
				
			counter = 0
			next_timing = randi_range(15,30)
			dir_idx += 1
			if dir_idx >= dir_arr.size():
				dir_idx = 0
				dir_arr = shuffle(dir_arr)

		counter+= 1
