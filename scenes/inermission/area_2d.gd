extends Area2D

func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		
		print_debug("released")
		GameState.set_state(GameState.State.ON_STAGE)
