extends GadgetButton

func clicked_action():
	get_parent().get_parent().find_child("PackSwapWindow").set_pack(null)
	get_parent().get_parent().find_child("PackSwapWindow").open()
