extends SellingItem
class_name PackView

var pack:ToppingPack
var cp:CardPlace

var cs_size_origin
var cs_position_origin
enum Mode {NONE, DROP,BUY}
var mode:
	get():
		return _mode
	set(m):
		_mode = m
		lock_for_drag = (_mode == Mode.NONE)
		$Price.visible = (_mode == Mode.BUY)
var _mode = Mode.NONE

static var pack_view = preload("res://scenes/ui/pack_view.tscn")
var saved_layer

static func create():
	return pack_view.instantiate()
		
func set_pack(p:ToppingPack):
	pack = p
	$Label.text = pack.pack_name
	for id in pack.get_topping_ids():
		var card = Loader.topping_loader.create_topping_card(id)
		cp.add_card(card,null,true)
		card.lock_for_drag = true
		
	$Price.text =  "$"+str(selling_price())
	cp.onoff(false)
	$ColorIcon.colors = p.colors
	$RarityIcon.rarity = p.rarity

func _ready():
	super._ready()
	
	cp = $CardPlace as CardPlace
	#mouse_entered.connect(_on_mouse_enterd)
	#mouse_exited.connect(_on_mouse_exited)
	cp.visible = false
	
	call_deferred("overlay_pos_align")
	
	EventBus.pointer_clicked.connect(_on_pointer_clicked)
	
	
	
func overlay_pos_align():
	#
	#$overlayGuidance/CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	#$overlayGuidance/CollisionShape2D.shape.size.x = 5
	#$overlayGuidance/CollisionShape2D.shape.size.y = GameSetting.card_height
	#$overlayGuidance.global_position.y += GameSetting.card_height/2
	
	if global_position.y >= GameSetting.world_heigh / 2 * 1:
		#$overlayGuidance.global_position.y -= GameSetting.card_height + 210
		$CardPlace.global_position.y -= GameSetting.card_height + 250
		#$overlayGuidance/CollisionShape2D.shape.size.y += 55
	if global_position.x >= GameSetting.world_width / 2 * 1:
		#$overlayGuidance.global_position.x -= GameSetting.card_width *2
		$CardPlace.global_position.x -= GameSetting.card_width *2
		
	#cs_size_origin = $overlayGuidance/CollisionShape2D.shape.size
	#cs_position_origin = $overlayGuidance/CollisionShape2D.position
	
	#saved_layer = $overlayGuidance.collision_layer
	#$overlayGuidance.collision_layer = 0
	
func overlay_show():
	#if not InteractionController.check_overlay_activatable(self):
		#return
	#$overlayGuidance.collision_layer = saved_layer
	#expand(true)
	$overlay.visible = true
	 

func overlay_hide():
	#InteractionController.deactivate_overlay(self)
	#$overlayGuidance.collision_layer = 0
	#expand(false)
	$overlay.visible = false

func selling_price():
	return pack.price

func get_id():
	return {"topping_pack_id":100}
	
var expanded = false
func expand(flag):
	expanded = flag
	if flag:
		cp.onoff(true)
		
		#var cs = $overlayGuidance/CollisionShape2D as CollisionShape2D
		
		#
		#cs.position
		#var w1 =  cs.shape.size.x
		#var h1 =  cs.shape.size.y
		#var w2 = cs.shape.size.x + cp.get_size().x
		#var h2 = cp.get_size().y 
		#cs.shape.size.x = w2
		##cs.shape.size.y = h2
		#cs.position.x += (w2-w1) / 2
		#cs.position.y += (h2-h1) / 2
	else:
		cp.onoff(false)
		#
		#var cs = $overlayGuidance/CollisionShape2D as CollisionShape2D
		#
		#cs.shape.size = cs_size_origin
		#cs.position = cs_position_origin
		#
		
func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		expand(false)
	super.on_clicked(event)


func on_clicked_right(event: InputEvent):
	if event is InputEventMouseButton:
		expand(not expanded)
	
func _on_pointer_clicked(node):
	if node != self:
		expand(false)
