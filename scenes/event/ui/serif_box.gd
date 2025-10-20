extends Node2D

var box:Control
func _ready():
	box = $vb as Control
	
	add_serif("あいうえおかきくえこ")
	
func add_selection(selection_id,serif_id):
	var selection = load("res://scenes/event/ui/serif_selector.tscn").instantiate()
	selection.set_selection(selection_id,serif_id)
	box.add_child(selection)
	$click.visible = false
	
func cleanup():
	var children = box.get_children()
	for child in children:
		child.queue_free()
	$click.visible = false

func add_serif(serif_id,add = false):
	if not add:
		cleanup()
	var item = load("res://scenes/event/ui/serif_item.tscn").instantiate()
	item.text = tr(serif_id)
	box.add_child(item)
	$click.visible = true

func add_comment(serif_id,add = false):
	if not add:
		cleanup()
	var item = load("res://scenes/event/ui/serif_item.tscn").instantiate()
	item.text = tr(serif_id)
	box.add_child(item)
	$click.visible = false
