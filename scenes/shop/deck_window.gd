extends Node2D

#var pack_list:Array[ToppingPack]
var n_rows = 2
var _pack_list:Array[PackView] = []
var mode = PackView.Mode.NONE

func set_deck(pack_list):
	for p in _pack_list:
		remove_child(p)
	_pack_list = []
	
	var n_columns = ceili(pack_list.size()/n_rows)
	var width = ($start.position.x - $end.position.y)/n_columns
	var height = ($start.position.y - $end.position.y)/n_rows
	
	for i in pack_list.size():
		
		var pv =  PackView.create()
		add_child(pv)
		
		var y = width * (int(i) % n_columns)
		var x = height * floori(i / n_columns)
		pv.position = $start.position -  Vector2(x,y) 
		pv.set_pack(pack_list[i])
		_pack_list.append(pv)
		
	_apply_mode()

func _ready():
	
	call_deferred("init")
	

func init():
	set_deck(GameState.run.pack_list)
	
func packs()->Array[PackView]:
	return _pack_list

func set_mode(m):
	mode = m
	_apply_mode()

func _apply_mode():
	#print(_pack_list)
	for pack in _pack_list:
		pack.mode = mode
