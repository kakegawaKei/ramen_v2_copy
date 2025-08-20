class_name ToppingCard
extends Card


var data:ToppingData

func _ready():	
	type = Type.TOPPING

	

func _input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if is_selectable:
			# クリック情報を作ってEventBus経由で通知
			var local_pos := to_local(event.position)
			EventBus.interaction__card_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))
			print_debug("clicked")

func set_data(_data: ToppingData):
	data = _data
	
	for c in data.colors:
		if c != "white":
			find_child(c).visible = true
	
	$Score.text = str(data.score)
	$Name.text = data.topping_name
	
	$Effect.text = ""
	
	$Rality.text = ""
	for i in data.rarity:
		$Rality.text += "☆"
	
	for effect in data.topping_effects:
		match effect.effect_id:
			"ef_multiply":
				$Effect.text += "x" + str(effect.scale)
			"ef_additional_play":
				$Effect.text += "+1 card"
			"ef_wild":
				$Effect.text += "Wild"
			
func consume(score):
	$NumberIndicator.set_number(score)
	await get_tree().create_timer(GameSetting.aBeat*2).timeout
	$NumberIndicator.visible = false
