extends GadgetButton

func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		
		print_debug("released")
		GameState.set_state(GameState.State.ON_STAGE)

func _ready():
	EventBus.ramen_incoming.connect(_on_ramen_incoming)
	visible = false
	
func clicked_action():
	#override
	var go_to_scoreing =false
	EventBus.finish_card_play.emit(go_to_scoreing)
	visible = false

func _on_ramen_incoming():
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	visible = true

func _on_ramen_exit():
	visible = false
