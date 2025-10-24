extends Node2D

var _dl = true
var dir_left:
	set(x):
		if _dl != x:
			scale *= Vector2(-1,1)
		_dl = x
	get():
		return _dl

var is_walking = false

func loop():
	var idx = randi()%4
	if is_walking:
		return
	is_walking = true
	
	for i in range(4):
		get_child(i).visible = false
	get_child(idx).visible = false
	for i in range(10):
		if not get_tree():
			return
		await get_tree().create_timer(GameSetting.aBeat).timeout
			
		#if (idx % 2) == 0:
			#await get_tree().create_timer(GameSetting.aBeat*1).timeout
		get_child(idx).visible = false
		#d = -550
		idx = (idx + 1) % 4
		
		var d = -250
		if not dir_left:
			d *= -1
		get_child(idx).visible = true
		global_position += Vector2(d,0)
	is_walking = false
