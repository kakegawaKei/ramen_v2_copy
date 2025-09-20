extends Node2D

var pack
func _ready():
	#call_deferred("init")
	init()
	
func init():
	$DeckWindow.set_mode(PackView.Mode.DROP)
func set_pack(_pack:PackView):
	if _pack:
		var npv = PackView.create() as PackView
		add_child(npv)
		npv.position = $new_pack.position
		npv.set_pack(_pack.pack)
		npv.mode = PackView.Mode.NONE

		pack = _pack
		$DropArea.visible = true
	else:
		$DropArea.visible = false

func close():
	position.y += 1080
func open():
	position.y -= 1080
	$DeckWindow.set_deck(GameState.run.pack_list)
