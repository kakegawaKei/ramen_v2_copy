extends Area2D

@export var pack_id = "pack01_normal"

var pack
func _ready():
	pack = Loader.pack_loader.create_topping_pack(pack_id)
	
	
func _input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	
	if event is InputEventMouseButton and event.pressed:
		 #クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		EventBus.interaction__packbutton_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))
		print_debug("clicked")
		
		
