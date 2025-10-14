extends Node2D

var pack_view
var pack_view_source
var dwp


enum Mode {VIEW,SWAP}
var mode
var gp_origin
var price_orig_text

func _ready():
	#call_deferred("init")
	dwp = $DeckWindow.position
	EventBus.open_pack_swap_window.connect(_on_open_pack_swap_window)
	call_deferred("init")
	price_orig_text = $price.text
	
func init():
	$DeckWindow.set_mode(PackView.Mode.DROP)
	gp_origin = global_position
	$DeckWindow.behave_as_independent_window=false
	
	
func set_pack(_pack_view:PackView):
	pack_view_source = _pack_view
	var copy_of_pack_view = PackView.create() as PackView
	pack_view = copy_of_pack_view
	add_child(copy_of_pack_view)
	pack_view.position = $new_pack.position
	
	pack_view.set_pack(Loader.pack_loader.create_topping_pack(_pack_view.pack.pack_id))
	pack_view.mode = PackView.Mode.NONE

	$price.text = price_orig_text.replace("{x}",str(_pack_view.selling_price()))


func close():
	global_position = gp_origin
	
	#モード初期化
	remove_child(pack_view)
	
func open():
	global_position = global_position- Vector2(0,1080)
	$DeckWindow.update_deck()
	$DeckWindow.set_mode(PackView.Mode.DROP)
	$EasyButton.visible = true
	
func _on_open_pack_swap_window():
	open()

func deck_update():
	$DeckWindow.update_deck()

	pack_view.visible = false

func find_pack_view_idx(item):
	return $DeckWindow.packs().find(item)

func lock():
	$DeckWindow.set_mode(PackView.Mode.NONE)
	$EasyButton.visible = false
