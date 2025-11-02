extends Node2D

func _ready():
	InteractionController.set_state(InteractionController.State.PLAYING)
	
	#await get_tree().create_timer(GameSetting.aBeat*16).timeout
	$title.visible=true
	

	# get アンケートID
	
	var data = SaveLoader.load_latest_save(false)
	if data:
		var uid = data["data"]["run"]["timestamp_str"].substr(8,4)
		$user_id.text  = "最後にプレイされた方のアンケートIDは　"+uid+"　です"
	else:
		$user_id.text  = ""
	
