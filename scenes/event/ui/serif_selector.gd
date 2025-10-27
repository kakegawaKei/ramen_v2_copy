extends Button

var selection_id = "sample"
var serif_id = "test"

func _ready():
	pressed.connect(_button_pressed)

func set_selection(selection_id,serif_id):
	self.selection_id = selection_id
	self.serif_id = serif_id
	text = "> " + GameTerm.replace_terms(tr(serif_id))
	
func _button_pressed():
	print_debug(selection_id,serif_id)
	EventBus.serif_selected.emit(selection_id,serif_id)
