extends EasyButton


func _ready():
	if SaveLoader.exist_running_savedata():
		lable = tr("continue") 
	else:
		lable = tr("newgame") 

func clicked_action():
	GameState.start_game()

	
