# InteractionController.gd
extends Node2D
const CLICKABLE_MASK := 1 << 7 # 8-1
const OVERLAY_MASK := 1 << 5 # 6-1

var hovered_items = []
var _hover_cooldown_ms := 100
var _last_hover_ms := -1

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		print_debug("clicked")
		
		if  InteractionController.state in [ InteractionController.State.PLAYING, InteractionController.State.INTERMISSION, InteractionController.State.CARD_PLAIED]:
			var top := _pick_topmost_area(e.position, true)
			print_debug(top)
			if top:
				if top.has_method("on_clicked"):
					top.call("on_clicked", e)
		
		elif e.pressed and InteractionController.state == InteractionController.State.IDLE:
			InteractionController.fast_forward()
		elif e.pressed and InteractionController.state == InteractionController.State.STAGE_RESULT:
			InteractionController.fast_forward()
		elif e.pressed and InteractionController.state == InteractionController.State.WAIT_FOR_CLICK_SOMEWHERE:
			EventBus.click_somewhere.emit()
		elif not e.pressed and InteractionController.state == InteractionController.State.EVENT:
			EventBus.click_for_event.emit()
				
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT:
		print_debug("right_clicked")
		if e.pressed and InteractionController.state == InteractionController.State.IDLE:
			InteractionController.fast_forward()
		if e.pressed and InteractionController.state == InteractionController.State.STAGE_RESULT:
			InteractionController.fast_forward()
	elif e is InputEventMouseMotion:
		if InteractionController.grabbing():
			return
		var now := Time.get_ticks_msec()
		if now - _last_hover_ms >= _hover_cooldown_ms:
			_last_hover_ms = now
			_update_hover(e.position)

func _update_hover(global_pos: Vector2) -> void:
	var top := _pick_topmost_area(global_pos,false)
	#print(top)
	if not top:
		
		for hoverd_item in hovered_items:
			if not is_instance_valid(hoverd_item):
				continue
			if hoverd_item.has_method("overlay_hide"):
				hoverd_item.overlay_hide()
		hovered_items = []
		return
	#print("_update_hover")
	if top in hovered_items:
		return
	#
	var new_array = []
	for hoverd_item in hovered_items:
		if not is_instance_valid(hoverd_item):
			continue
		if not hoverd_item:
			continue
		if hoverd_item.is_ancestor_of(top):
			#print("oya")
			new_array.append(hoverd_item)
		else:
			#print("noya")
			if hoverd_item.has_method("overlay_hide"):
				hoverd_item.overlay_hide()
	hovered_items = new_array
	hovered_items.append(top)
	if top.has_method("overlay_show"):
		top.overlay_show()
		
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
