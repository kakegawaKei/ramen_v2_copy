extends Node

enum Mode { IDLE, SELECT, REMOVE }
var mode: Mode = Mode.SELECT  # プレイヤーターン中の通常はSELECT
var player_turn: bool = true

func _ready() -> void:
	EventBus.interaction__card_clicked.connect(_on_card_clicked)


func _on_card_clicked(card: Node, info) -> void:
	print_debug("_on_card_clicked")
	if not player_turn:
		return  # プレイヤーターン外は何もしない

	match mode:
		Mode.SELECT:
			if card.is_selected:
				card.selected(false)
			else:
				card.selected(true)
