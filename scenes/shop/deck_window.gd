extends Node2D

#var pack_list:Array[ToppingPack]
var n_rows = 2
var _pack_list:Array[PackView] = []
var mode = PackView.Mode.NONE
var gp_origin

var _behave_as_independent_window = true
@export var behave_as_independent_window:= true:
	set(x):
		_behave_as_independent_window = x
		$EasyButton.visible = x
		$title.visible = x
	get():
		return _behave_as_independent_window


func _ready():
	#call_deferred("init")
	gp_origin = global_position
	EventBus.open_deck_window.connect(_on_open_deck_window)
	
	
func set_deck(pack_list):
	remove_packs()
	
	var n_columns = ceili(pack_list.size()/n_rows)
	var width = ($start.position.x - $end.position.y)/n_columns
	var height = ($start.position.y - $end.position.y)/n_rows
	
	for i in pack_list.size():
		
		var pv =  PackView.create()
		_pack_list.append(pv)
		add_child(pv)
		
		var y = width * (int(i) % n_columns)
		var x = height * floori(i / n_columns)
		pv.position = $start.position -  Vector2(x,y) 
		pv.set_pack(pack_list[i])
		
	_apply_mode()

func remove_packs():
	for p in _pack_list:
		remove_child(p)
		p.queue_free()
	_pack_list = []
	

	
func packs()->Array[PackView]:
	return _pack_list

func set_mode(m):
	mode = m
	_apply_mode()

func _apply_mode():
	#print(_pack_list)
	for pack in _pack_list:
		pack.mode = mode

func _on_open_deck_window():
	if behave_as_independent_window:
		open()
	
func open():
	if behave_as_independent_window:
		global_position = gp_origin - Vector2(0,1080)
		update_deck()
		EventBus.open_click_stopper.emit(self,true)

func update_deck():
	set_deck(GameState.run.pack_list)
	
func close():
	global_position = gp_origin
	EventBus.open_click_stopper.emit(self,false)
