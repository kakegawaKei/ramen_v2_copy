class_name ToppingCard
extends Card


var data:ToppingData
var score_mult = 1
var destination
var origin
var score_bonus = 0

func _ready():	
	type = Type.TOPPING
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	lock_for_drag = false
	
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
	draw()
func draw():
	$Score.text = str(data.score)
	
	if score_bonus > 0:
		$Score.text += " +" +str(score_bonus)
		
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
	
