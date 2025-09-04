extends SellingItem

var pack:ToppingPack
var cp:CardPlace

var cs_size_origin
var cs_position_origin

func set_pack(p):
	pack = p
	$Label.text = pack.pack_name
	for id in pack.get_topping_ids():
		var card = Loader.topping_loader.create_topping_card(id)
		cp.put_draggable(card,null,true)
		card.lock_for_drag = true
		
	$Price.text =  "$"+str(selling_price())

func _ready():
	super._ready()
	
	cp = $CardPlace as CardPlace
	#mouse_entered.connect(_on_mouse_enterd)
	#mouse_exited.connect(_on_mouse_exited)
	cp.visible = false
	
	$overlayGuidance/CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	cs_size_origin = $overlayGuidance/CollisionShape2D.shape.size
	cs_position_origin = $overlayGuidance/CollisionShape2D.position
	
func overlay_show():
	#if not InteractionController.check_overlay_activatable(self):
		#return
	expand(true)

func overlay_hide():
	#InteractionController.deactivate_overlay(self)
	expand(false)

func selling_price():
	return 100

func get_id():
	return {"topping_pack_id":100}
func expand(flag):
	if flag:
		cp.visible = true
		
		var cs = $overlayGuidance/CollisionShape2D as CollisionShape2D
		
		
		cs.position
		var w1 =  cs.shape.size.x
		var h1 =  cs.shape.size.y
		var w2 = cs.shape.size.x + cp.get_size().x
		var h2 = cp.get_size().y 
		cs.shape.size.x = w2
		#cs.shape.size.y = h2
		cs.position.x += (w2-w1) / 2
		#cs.position.y += (h2-h1) / 2
	else:
		cp.visible = false
		
		var cs = $overlayGuidance/CollisionShape2D as CollisionShape2D
		
		cs.shape.size = cs_size_origin
		cs.position = cs_position_origin
		
		

func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		expand(false)
	super.on_clicked(event)
