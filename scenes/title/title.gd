extends Node2D

func _ready():
	InteractionController.set_state(InteractionController.State.PLAYING)
	
	#await get_tree().create_timer(GameSetting.aBeat*4).timeout
	$title.visible=true
	
	var dir := DirAccess.open("res://data/ramen")
	if dir:
		print("res://data/ramen の中身:")
		dir.list_dir_begin()
		var name := dir.get_next()
		while name != "":
			print(" - ", name)
			name = dir.get_next()
		dir.list_dir_end()
	else:
		print("res://data/ramen がありません")

	print("pack.txt exists? ", FileAccess.file_exists("res://data/ramen/pack.txt"))
