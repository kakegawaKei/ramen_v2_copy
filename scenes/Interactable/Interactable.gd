extends Area2D  # または Node2D や Control、必要に応じて

class_name Interactable

enum INTERACT_TYPE {GRAB, PUSH}
var interact_type = INTERACT_TYPE.GRAB
var grab_blockers = []

var is_grab = false

	
func on_grab(hand: Node):
	pass  # 継承先でオーバーライド

func on_release(hand: Node):
	pass  # 継承先でオーバーライド


func _is_exist_grab_blocker():
	return grab_blockers.size() > 0
	
func is_grabbable()->bool:
	if _is_exist_grab_blocker():
		print_debug(self, " is blocked by ",grab_blockers)
		return false
	return true


func on_push(hand: Node):
	pass  # 継承先でオーバーライド

func is_pushable()->bool:
	return false
	
	
func grab_block(new_blocker):
	grab_blockers.append(new_blocker)
	
func grab_block_release(releaser):
	if releaser in grab_blockers:
		grab_blockers.remove_at(grab_blockers.find(releaser))
	else:
		print_debug(self, " is not blocked by " , releaser )
		
