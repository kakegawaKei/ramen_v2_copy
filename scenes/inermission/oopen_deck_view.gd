extends GadgetButton

func clicked_action():
	if visible:
		EventBus.open_deck_window.emit()
