# InteractionController.gd
extends Node2D
const CLICKABLE_MASK := 1 << 7 # 8-1
const OVERLAY_MASK := 1 << 5 # 6-1

#var hovered_items = []
var hovered_item = null
var _hover_cooldown_ms := 30
var _last_hover_ms := -1

var _esc_pressed_at_ms: int = -1


# Load the custom images for the mouse cursor.
var pointer_normal = load("res://assets/my_assets/images/ui/pointer_normal.png")
var pointer_grab = load("res://assets/my_assets/images/ui/pointer_grab.png")
var pointer_gn = load("res://assets/my_assets/images/ui/pointer_go_next.png")
var pointer_ff = load("res://assets/my_assets/images/ui/pointer_fast_foward.png")


func _ready():
	_set_pointer(pointer_normal,0)
	EventBus.interaction_state_change.connect(_on_interaction_state_change)
	
var _set_pointer_priority= 0
func _set_pointer(img:Texture,priority):
	if priority < _set_pointer_priority:
		return
	Input.set_custom_mouse_cursor(img ,0,img.get_size()/4)
	
func _on_interaction_state_change(state):
	match state:
		InteractionController.State.IDLE:
			_set_pointer(pointer_ff,0)
		InteractionController.State.STAGE_RESULT:
			_set_pointer(pointer_ff,0)
		InteractionController.State.INTERMISSION:
			_set_pointer(pointer_normal,0)
		InteractionController.State.CARD_PLAIED:
			_set_pointer(pointer_normal,0)
		InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE:
			_set_pointer(pointer_normal,0)
		InteractionController.State.EVENT:
			_set_pointer(pointer_normal,0)
		InteractionController.State.PLAYING:
			_set_pointer(pointer_normal,0)
			
	pass

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		print_debug("clicked")
		var top := _pick_topmost_area(e.position, true)
		print_debug(top)
		EventBus.pointer_clicked.emit(top)
		
		if  InteractionController.state in [ InteractionController.State.PLAYING, InteractionController.State.INTERMISSION
		, InteractionController.State.CARD_PLAIED, InteractionController.State.BUYING_EFFECT]:
			if top:
				if top.has_method("on_clicked"):
					top.call("on_clicked", e)
						
		
		elif e.pressed and InteractionController.state == InteractionController.State.IDLE:
			InteractionController.fast_forward()
		elif e.pressed and InteractionController.state == InteractionController.State.STAGE_RESULT:
			InteractionController.fast_forward()
		elif e.pressed and InteractionController.state == InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE:
			EventBus.click_somewhere.emit()
		elif InteractionController.state == InteractionController.State.EVENT:
			# UIのclick寄港で対応するのでなにもしない
			pass
				
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT:
		var top := _pick_topmost_area(e.position, true)
		print_debug(top)
		print_debug("right_clicked")
		EventBus.pointer_clicked.emit(top)
		
		if e.pressed and InteractionController.state == InteractionController.State.IDLE:
			InteractionController.fast_forward()
		if e.pressed and InteractionController.state == InteractionController.State.STAGE_RESULT:
			InteractionController.fast_forward()
		if e.pressed and InteractionController.state in [ InteractionController.State.PLAYING, InteractionController.State.INTERMISSION
		, InteractionController.State.CARD_PLAIED, InteractionController.State.BUYING_EFFECT]:
			if top:
				if top.has_method("on_clicked_right"):
					top.call("on_clicked_right", e)
	elif e is InputEventMouseMotion:
		if not InteractionController.grabbing():
				
			var now := Time.get_ticks_msec()
			if now - _last_hover_ms >= _hover_cooldown_ms:
				_last_hover_ms = now
				_update_hover(e.position)
			
	# ESC長押し
	elif e is InputEventKey and e.keycode == KEY_ESCAPE:
		if e.pressed and not e.echo:
			_esc_pressed_at_ms = Time.get_ticks_msec()
		elif not e.pressed and _esc_pressed_at_ms > 0:
			if Time.get_ticks_msec() - _esc_pressed_at_ms >= 2000:
				print_debug("long press esc")
				GameState.halt_run()
				
			_esc_pressed_at_ms = -1

func _update_hover(global_pos: Vector2) -> void:
	var top := _pick_topmost_area(global_pos,false)
	#print(top)
	if not top:
		if is_instance_valid(hovered_item):
			if hovered_item.has_method("overlay_hide"):
				hovered_item.overlay_hide()
		hovered_item = null	
	elif top:
		if top != hovered_item:
			if is_instance_valid(hovered_item):
				if hovered_item.has_method("overlay_hide"):
					hovered_item.overlay_hide()
			hovered_item = null	
			if top.has_method("overlay_show"):
				top.overlay_show()
				hovered_item = top	
		#
	#if not top:
		#for hoverd_item in hovered_items:
			#if is_instance_valid(hoverd_item):
				#if hoverd_item.has_method("overlay_hide"):
					#hoverd_item.overlay_hide()
		#hovered_items = []
		#return
	##print("_update_hover")
	#elif top in hovered_items:
		#return
	##
	#var new_array = []
	#for hoverd_item in hovered_items:
		#if not is_instance_valid(hoverd_item):
			#continue
		#if not hoverd_item:
			#continue
		#if hoverd_item.is_ancestor_of(top):
			##print(top)
			##print("oya")
			#new_array.append(hoverd_item)
		#else:
			##print(top)
			##print("noya")
			#if hoverd_item.has_method("overlay_hide"):
				#hoverd_item.overlay_hide()
	#hovered_items = new_array
	#hovered_items.append(top)
	#if top.has_method("overlay_show"):
		#top.overlay_show()
		
func _pick_topmost_area(global_pos: Vector2, for_click) -> Area2D:
	#print_debug("pta")
	if InteractionController.dragging_card:
		return InteractionController.dragging_card
	var p := PhysicsPointQueryParameters2D.new()
	p.position = global_pos
	p.collide_with_areas = true
	p.collide_with_bodies = false
	
	if for_click:
		p.collision_mask = CLICKABLE_MASK
	else:
		p.collision_mask = OVERLAY_MASK
	#p.max_results = 64

	var hits := get_world_2d().direct_space_state.intersect_point(p,16)
	# 前面順（CanvasLayer > z_index(合成) > 兄弟順）
	if for_click:
		hits = hits.filter(func(x):return x["collider"].has_method("on_clicked"))
	hits = hits.filter(func(x):return x["collider"].is_visible_in_tree())
		
	if hits.is_empty(): return null
	hits.sort_custom(Callable(self, "_cmp_frontmost"))
	return hits[0].collider as Area2D

func _cmp_frontmost(a, b) -> bool:
	var A := a.collider as CanvasItem
	var B := b.collider as CanvasItem
	var za := _global_z(A); var zb := _global_z(B)
	if za != zb: return za > zb
	return A.get_index() > B.get_index()

func _canvas_layer(c: CanvasItem) -> int:
	var n: Node = c 
	while n:
		if n is CanvasLayer: 
			return (n as CanvasLayer).layer
			n = n.get_parent(); 
	return 0

func _global_z(c: CanvasItem) -> int:
	var z := 0; var cur := c
	while cur:
		z += cur.z_index
		if not cur.z_as_relative: break
		cur = cur.get_parent() as CanvasItem
	return z
