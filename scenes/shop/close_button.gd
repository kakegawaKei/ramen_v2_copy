extends EasyButton

func clicked_action():
	if visible:
		get_parent().close()
