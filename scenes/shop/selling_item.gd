extends Area2D
class_name SellingItem

var destination
var origin
var score_bonus = 0
var lock_for_drag = false

func _ready():	
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	lock_for_drag = false
	
	
func _on_area_entered(area: Area2D) -> void:
	if area.has_method("buy_item"):
		destination = area
		print_debug("set_destination:",area)


func _on_area_exited(area: Area2D) -> void:
	if area == destination:
		destination = null
		print_debug("remove_destination:",area)

func selling_price():
	return 0

func back_to_origin():
	global_position = origin

func leave_current_loccation():
	get_parent().remove_child(self)


func _input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if lock_for_drag:
		return
	if event is InputEventMouseButton and event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		EventBus.draggable_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))
		print_debug("clicked")
	elif event is InputEventMouseButton and not event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		EventBus.draggable_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))
		print_debug("released")

func move_to(a,b):
	pass
