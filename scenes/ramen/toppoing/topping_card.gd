class_name ToppingCard
extends Area2D

var data:ToppingData
var is_selected = false


#func _ready():
	#input_event.connect(_on_input_event)
func selected(v):
	is_selected = v
	
	$Selected.visible = is_selected
	

func _input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		# クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		EventBus.interaction__card_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))
		print_debug("clicked")

func set_data(_data: ToppingData):
	data = _data
	
	for c in data.colors:
		$Label.text += c + "/"

	$Label.text += "\n"
	$Label.text += str(data.score)
