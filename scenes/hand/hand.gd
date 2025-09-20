extends Node2D
class_name Hand

var held_item: Interactable = null
var locked_target
	
func _ready():
	EventBus.interactable_notice_action.connect(_on_interactable_notice_action)
	EventBus.interactable_denotice_action.connect(_on_interactable_denotice_action)
	
func _process(delta):
	# マウス位置に追従
	global_position = get_viewport().get_mouse_position()
	if held_item:
		held_item.global_position = global_position

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		if event.pressed and not held_item:
			print_debug("_try_interact")
			_try_interact()
		elif event.pressed and held_item:
			print_debug("_release")
			_release()

func _try_interact():
	# ポインターが重なっている Interactable を探す
	var space_state = get_world_2d().direct_space_state
	var param = PhysicsPointQueryParameters2D.new()
	param.collide_with_areas = true
	param.collide_with_bodies = true
	param.exclude = []
	param.collision_mask = 4294967295
	param.position = global_position


	var result = space_state.intersect_point(param)
	for hit in result:
		var obj = hit.collider
		if obj is Interactable:
			
			if locked_target:
				if locked_target != obj:
					return
					
			if obj.interact_type == Interactable.INTERACT_TYPE.GRAB and  obj.is_grabbable():
				consume_lock()
				remove_action_notice()
				held_item = obj.on_grab(self)
				#obj.get_parent().remove_child(obj)
				#add_child(obj)
				held_item.is_grab = true
				
				print_debug("grab ",held_item)
				
				EventBus.emit_signal("hand_interect_Interectable",self,Interactable.INTERACT_TYPE.GRAB,obj)
				return
			if obj.interact_type == Interactable.INTERACT_TYPE.PUSH and  obj.is_pushable():
				consume_lock()
				remove_action_notice()
				held_item = null
				obj.on_push(self)
				
				print_debug("push ",held_item)
				EventBus.emit_signal("hand_interect_Interectable",self,Interactable.INTERACT_TYPE.PUSH,obj)
				return
			

func _release():
	if held_item:

		if locked_target:
			if locked_target != held_item.destination:
				return
		
		consume_lock()
		remove_action_notice()
		held_item.on_release(self)
		held_item.is_grab = false
		EventBus.emit_signal("hand_release_Interectable", self,held_item)
		held_item = null


func lock(new_locked_target):
	locked_target = new_locked_target
	print_debug("locked by ",locked_target)

func unlock():
	locked_target = null
	print_debug("unlocked")
	
func is_locked():
	if locked_target:
		return true
	return false

func _on_interactable_notice_action(item :Interactable,action_list):
	print_debug("_on_interactable_notice_action ",item)
	if held_item and held_item != item:
		return
	var text = ""
	for action in action_list:
		text += GameTerm.replace_terms(tr(action))
		text += ":"
		text += GameTerm.replace_terms(tr(action_list[action]))
	$action_name.text = text
	
func _on_interactable_denotice_action(item :Interactable,actin_list):
	if held_item and held_item != item:
		return
	print_debug("_on_interactable_notice_action ",item)
	remove_action_notice()
	
func remove_action_notice():
	$action_name.text = ""

func consume_lock():
	if locked_target:
		lock(Node.new())
