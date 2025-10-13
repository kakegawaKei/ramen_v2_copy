extends Node2D

var pack_view
var pack_view_source
var dwp

var swaped = false
func _ready():
	#call_deferred("init")
	init()
	dwp = $DeckWindow.position
	
func init():
	$DeckWindow.set_mode(PackView.Mode.DROP)
func set_pack(_pack_view:PackView):
	if _pack_view:
		pack_view_source = _pack_view
		var npv = PackView.create() as PackView
		add_child(npv)
		npv.position = $new_pack.position
		
		npv.set_pack(Loader.pack_loader.create_topping_pack(_pack_view.pack.pack_id))
		npv.mode = PackView.Mode.NONE

		pack_view = npv
		$DropArea.visible = true
		$DeckWindow.position = dwp
		$title.visible = true
		$title2.visible = true
		$title3.visible = false
	else:
		pack_view_source = null
		pack_view = null
		$DropArea.visible = false
		$title.visible = false
		$title2.visible = false
		$title3.visible = true
		$DeckWindow.set_mode(PackView.Mode.NONE)
		$DeckWindow.position = dwp + Vector2(0,-200)

func close():
	position.y += 1080
	
	if pack_view:
		remove_child(pack_view)
	if pack_view_source and swaped:
		get_parent().remove_holding_pack_view(pack_view_source)
func open():
	position.y -= 1080
	$DeckWindow.set_deck(GameState.run.pack_list)
