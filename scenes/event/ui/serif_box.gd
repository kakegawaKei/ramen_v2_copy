extends Node2D

var box:Control
var click_pos
func _ready():
	box = $vb as Control
	
	add_serif("あいうえおかきくえこ")
	$ColorRect.gui_input.connect(_on_gui_input)
	$ColorRect.mouse_entered.connect(_on_mouse_entered)
	$ColorRect.mouse_exited.connect(_on_mouse_exited)
	
	click_pos = $click.position
	
	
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
	item.text = GameTerm.replace_terms(tr(serif_id))
	box.add_child(item)
	$click.visible = true

func add_comment(serif_id,add = false):
	if not add:
		cleanup()
	var item = load("res://scenes/event/ui/serif_item.tscn").instantiate()
	item.text = GameTerm.replace_terms(tr(serif_id))
	box.add_child(item)
	$click.visible = false
	
func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		print_debug("srif box clicked")
		EventBus.click_for_event.emit()

func _on_mouse_entered():
	$click.position = click_pos + Vector2(0,-20)
	
func _on_mouse_exited():
	$click.position = click_pos
	
