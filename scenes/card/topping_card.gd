class_name ToppingCard
extends Card


var data:ToppingData
var score_mult = 1
var destination
var origin
var score_bonus = 0
var ar_on = false

func _ready():	
	type = Type.TOPPING
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	lock_for_drag = false
	
	$window1.visible = false
	$window2.visible = false
	$window3.visible = false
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

func set_data(_data: ToppingData):
	data = _data
	
	for c in data.colors:
		if c != "white":
			find_child(c).visible = true
	$ColorIcon.colors = data.colors
	$RarityIcon.rarity = data.rarity

	for i in [1,2,3]:	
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
	
	draw()
func draw():
	$Score.text = str(data.score)
	
	if score_bonus > 0:
		$Score.text += " +" +str(score_bonus)
		
	$Name.text = data.topping_name
	#
	#$Effect.text = ""
	#
	#$Rality.text = ""
	#for i in data.rarity:
		#$Rality.text += "☆"
	#
	var color
	if data.colors.size() == 0:
		color = GameSetting.colors["normal"]	
	else:
		color = GameSetting.colors[data.colors[0]]
	$Score.add_theme_color_override("font_color",color)
	$Name.add_theme_color_override("font_color", color)
			
func consume():
	$img.visible=false
	$img_open.visible=true
	
	await get_tree().create_timer(GameSetting.aBeat).timeout
	visible = false
	await get_tree().create_timer(GameSetting.aBeat).timeout
	
func get_score():
	return (data.score + score_bonus) * score_mult

func mult_score_mult(mult):
	score_mult *= mult


func _on_area_entered(area: Area2D) -> void:
	if area.has_method("put_draggable") and area.type:
			
		if area.can_put_draggable(self):
			if area.type in [CardPlace.Type.SELECTED, CardPlace.Type.TRASH]:
				destination = area
				print_debug("set_destination:",area)
				pass # Replace with function body.
				EventBus.find_draggable_destination.emit(area, self)


func _on_area_exited(area: Area2D) -> void:
	if area == destination:
		destination = null
		print_debug("remove_destination:",area)
		EventBus.remove_draggable_destination.emit(area, self)

func add_score_bonus(bonus):
	score_bonus += bonus
	draw()


func back_to_origin():
	move_to(origin, GameSetting.aBeat/4)

func leave_current_loccation():
	get_parent().remove_card(self)		

func rarity():
	data.rarity

var _saved_layer = collision_layer
func onoff(flag):
	visible = flag
	# 一時的に物理ヒットさせない
	
	if flag:
		collision_layer = _saved_layer
	else:
		collision_layer = 0
	#for effect in effects:
		#effect.onnoff(flag)
	
func setup_ar():
	ar_on = true
	
	await get_tree().create_timer(GameSetting.aBeat/2).timeout
	
	$window3.visible = true
	$Name.visible = true
	$RarityIcon.visible = true
	
	await get_tree().create_timer(GameSetting.aBeat/2).timeout
	$window1.visible = true
	$ColorIcon.visible = true
	
	
	await get_tree().create_timer(GameSetting.aBeat/2).timeout
	$window2.visible = true
	$Score.visible = true
	
	for i in data.topping_effects.size():
			
		await get_tree().create_timer(GameSetting.aBeat/2).timeout
		find_child("ef"+str(i+1)).visible = true
	

func move_to(v, duration = -1):
	
	await super.move_to(v,duration)
	if not ar_on:
		setup_ar()
