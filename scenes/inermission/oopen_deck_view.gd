extends Area2D

func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		
		print_debug("released")
		get_parent().find_child("PackSwapWindow").set_pack(null)
		get_parent().find_child("PackSwapWindow").open()
