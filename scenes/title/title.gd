extends Node2D

func _ready():
	InteractionController.set_state(InteractionController.State.PLAYING)
	
	#await get_tree().create_timer(GameSetting.aBeat*4).timeout
	$title.visible=true
	pass
