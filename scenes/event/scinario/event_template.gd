class_name EventTemplate
extends Node2D

signal end_event()

var prev_state
func _ready():
	prev_state = InteractionController.state
	InteractionController.set_state(InteractionController.State.EVENT)
	call_deferred("main")
	
func end():
	InteractionController.set_state(prev_state)
	end_event.emit()
	await get_tree().create_timer(0.1).timeout
	queue_free()
	
func say(speaker,serif):
	$SerifBox.add_serif(speaker)
	$SerifBox.add_serif("",true)
	$SerifBox.add_serif(serif,true)
	await EventBus.click_for_event

func select(selectins):
	$SerifBox.add_serif("[you]")
	$SerifBox.add_serif("",true)
	for selection in selectins:
		$SerifBox.add_selection("dummy",selection)
		
	var a = await EventBus.serif_selected
	return a[1]
