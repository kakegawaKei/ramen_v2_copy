extends Node2D


func _ready():
	call_deferred("loop")
	scale *= Vector2(-1,1)
	
func loop():
	var idx = 0

	for i in range(10):
		await get_tree().create_timer(GameSetting.aBeat*2).timeout
		#if (idx % 2) == 0:
			#await get_tree().create_timer(GameSetting.aBeat*1).timeout
		get_child(idx).visible = false
		#d = -550
		idx = (idx + 1) % 4
		var d = 350 
		get_child(idx).visible = true
		global_position += Vector2(d,0)
	
	queue_free()
