class_name ToppingCard
extends Card


var data:ToppingData
var destination
var origin
var origin_rotation = 0

var score_mult = 1

var _showing_score_bonus = 0
var showing_score_bonus:
	get():
		return _showing_score_bonus
	set(v):
		_showing_score_bonus = v
		draw()
		
var score_bonus = 0
var ar_on = false
var lock_for_drag = false
var _override_colors = []
var override_colors:
	set(v):
		_override_colors = v
		if _override_colors.size() > 0:
			$ColorIcon.colors = _override_colors
		else:
			$ColorIcon.colors = data.colors
	get():
		return _override_colors

var colors:
	get():
		if _override_colors.size() > 0:
			return _override_colors
		else:
			return data.colors
func _ready():	
	type = Type.TOPPING
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	lock_for_drag = false
	
	$window1.visible = false
	$window2.visible = false
	#$window2.visible = false
	#$window3.visible = false
	$Name.visible = false
	$Score.visible = false
	$ef1.visible = false
	$ef2.visible = false
	$RarityIcon.visible = false
	$ColorIcon.visible = false
	
	#rotation = PI * randf_range(-0.05,0.05)
#
func on_clicked(event: InputEvent) -> void:
	if is_moving or lock_for_drag:
		return
	overlay_hide()
	for ef in [$ef1,$ef2]:
		ef.overlay_hide()
	if event is InputEventMouseButton and event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		origin_rotation = rotation
		original_parent = get_parent()
		EventBus.draggable_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))
		print_debug("clicked")
	elif event is InputEventMouseButton and not event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		var local_pos := to_local(event.position)
		EventBus.draggable_clicked.emit(self, ClickInfo.from_mouse_event(event, local_pos))
		print_debug("released")

func set_data(_data: ToppingData):
	data = _data
	
	for c in data.colors:
		if c != "white":
			find_child(c).visible = true
	$ColorIcon.colors = data.colors
	$RarityIcon.rarity = data.rarity

	for i in [1,2]:	
		var window = find_child("window"+str(i))		
		for n in window.find_children("*"):
			n.visible = false
		if data.colors.size() == 0:
			window.find_child("normal").visible = true
		else:
			window.find_child(data.colors[0]).visible = true
			
		
	var idx = 1
	for effect in data.topping_effects:
		find_child("ef"+str(idx)).effect = effect
		#find_child("ef"+str(idx)).visible = true 
		idx += 1
		if idx > 2:
			break
	
	$Name.text = tr(data.topping_name)
	
	var color
	if data.colors.size() == 0:
		color = GameSetting.colors["normal"]	
	else:
		color = GameSetting.colors[data.colors[0]]
	$Name.add_theme_color_override("font_color", color)
	$Score.add_theme_color_override("font_color",color)
	draw()
	
func draw():
	$Score.text = str(get_showing_score())
	if showing_score_bonus != 0 or score_mult != 1:
		$Score.add_theme_color_override("font_color", GameSetting.colors["boosted"])
	
			
func ready_to_opening():
	$img.visible=false
	$img_open1.visible=true
	#$img.visible=false
	#$img_open1.visible=false
	#$img_open2.visible=true
	rotation = -PI * 18/180
	
func consume():
	
	$img_open1.visible=false
	$img_open2.visible=true
	await get_tree().create_timer(GameSetting.aBeat/2).timeout
	off_ar()
	$img_open2.visible=false
	$img_open3.visible=true
	return
	
func get_score():
	return floori((data.score + score_bonus) * score_mult)
	
func get_showing_score():
	return floori((data.score + showing_score_bonus) * score_mult)
	
func mult_score_mult(mult):
	score_mult *= mult
	draw()


func _on_area_entered(area: Area2D) -> void:
	if not InteractionController.holding(self):
		return
	if area.has_method("put_draggable") and area.type:
			
		if area.can_put_draggable(self):
			if area.type in [CardPlace.Type.SELECTED, CardPlace.Type.TRASH]:
				destination = area
				print_debug("set_destination:",area)
				pass # Replace with function body.
				EventBus.find_draggable_destination.emit(area, self)


func _on_area_exited(area: Area2D) -> void:
	if not InteractionController.holding(self):
		return
	if area == destination:
		destination = null
		print_debug("remove_destination:",area)
		EventBus.remove_draggable_destination.emit(area, self)

func add_score_bonus(bonus):
	if bonus == 0:
		return
	score_bonus += bonus
	var t = create_tween()
	t.tween_property(self, "showing_score_bonus",score_bonus, GameSetting.effect_duration)
	#print_debug("add_score_bonus ", bonus,score_bonus)
	#score_bonus = a


var original_parent = null
func back_to_origin():
	print("MY PARENT IS ",original_parent)
	if original_parent is CardPlace:
		original_parent.add_card(self, global_position, false)
	else:
		move_to(origin, GameSetting.aBeat/4,origin_rotation)
		lock_for_drag = false

func leave_current_loccation():
	if get_parent().has_method("leave_card"):
		get_parent().leave_card(self)
	get_parent().remove_card(self)

func rarity():
	return data.rarity

var _saved_layer = collision_layer
func onoff(flag):
	#print_debug(flag)
	visible = flag
	# 一時的に物理ヒットさせない
	
	if flag:
		collision_layer = _saved_layer
	else:
		collision_layer = 0
	#for effect in effects:
		#effect.onnoff(flag)
	for ef in [$ef1,$ef2]:
		ef.onoff(flag)
func setup_ar():
	ar_on = true
	var x = 1024
	
	await get_tree().create_timer(GameSetting.aBeat/x).timeout
	
	#$window3.visible = true
	$Name.visible = true
	$RarityIcon.visible = true
	
	await get_tree().create_timer(GameSetting.aBeat/x).timeout
	$window1.visible = true
	$ColorIcon.visible = true
	
	
	await get_tree().create_timer(GameSetting.aBeat/x).timeout
	#$window2.visible = true
	$Score.visible = true
	
	for i in data.topping_effects.size():
			
		await get_tree().create_timer(GameSetting.aBeat/x).timeout
		find_child("ef"+str(i+1)).visible = true
	
	return
	
func off_ar():
	#$window3.visible = false
	$Name.visible = false
	$Name2.visible = false
	$RarityIcon.visible = false
	$window1.visible = false
	$ColorIcon.visible = false
	
	$Selectable.visible = false
	$window2.visible = false
	$Score.visible = false
	for i in data.topping_effects.size():
		find_child("ef"+str(i+1)).visible = false
	return
	

func move_to(v, duration = -1,rotation = 0):
	
	await super.move_to(v,duration,rotation)
	if not ar_on:
		await setup_ar()

	EventBus.card_move_finished.emit(self)
	return
#
func my_copy():
	var d = Loader.topping_loader.create_topping_card(data.topping_id)
	d.score_mult = score_mult
	d.score_bonus = score_bonus
	d.showing_score_bonus = score_bonus
	#print("saved bonus is ", score_bonus, d.score_bonus)
	d.override_colors = _override_colors
	d.draw()
	return d


var ovl_orig
func overlay_show():
	if not lock_for_drag:
		#if global_position:
			#ovl_orig = global_position
			#global_position.y = ovl_orig.y - 30
		$window2.visible = true
	pass
func overlay_hide():
	#if not lock_for_drag:
		#if global_position and ovl_orig:
			#global_position.y = ovl_orig.y
	$window2.visible = false
