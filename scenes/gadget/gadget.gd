extends Area2D

var target_class = ToppingCard
func _ready():
	#継承先クラスでは super()._ready() すること!!!
	
	EventBus.pointer_hold_item.connect(_on_pointer_hold_item)
	EventBus.pointer_release_item.connect(_on_pointer_release_item)

func _on_pointer_hold_item(item):
	if is_instance_of(item,target_class): 
		img_activate()
	
func _on_pointer_release_item(item):
	img_deactivate()

func img_activate():
	pass
	
func img_deactivate():
	pass
	
