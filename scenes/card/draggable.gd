extends Area2D
class_name Draggable


var destination
var origin
#var score_bonus = 0
var lock_for_drag = false
var original_parent

var location:Draggable_Place
var pend_for_exec = false

func _ready():	
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	lock_for_drag = false
	
	
func _on_area_entered(area: Area2D) -> void:
	if area.has_method("can_put_draggable"):
		if area.can_put_draggable(self):
			destination = area
			print_debug("set_destination:",area)			
			EventBus.find_draggable_destination.emit(area, self)


func _on_area_exited(area: Area2D) -> void:
	if area == destination:
		destination = null
		print_debug("remove_destination:",area)
		EventBus.remove_draggable_destination.emit(area, self)


func back_to_origin():
	if not get_parent():
		original_parent.add_child(self)
	global_position = origin

func leave_current_loccation():
	get_parent().remove_child(self)


func on_clicked(event: InputEvent) -> void:
	if lock_for_drag:
		return
	if event is InputEventMouseButton and event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		original_parent = get_parent()
		print_debug("clicked")
		EventBus.draggable_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))
		
	elif event is InputEventMouseButton and not event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		print_debug("released")
		EventBus.draggable_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))

func move_to(a,b):
	pass
