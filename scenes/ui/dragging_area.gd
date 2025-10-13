extends Area2D
class_name DraggingArea

#
#func _ready():
	#EventBus.find_draggable_destination.connect(_on_find_draggable_destination)
	#EventBus.remove_draggable_destination.connect(_on_remove_draggable_destination)
#
## 上書きしてね		
#func _on_find_draggable_destination(area, draggable):
	#if area != self:
		#return
#
#func _on_remove_draggable_destination(area, draggable):
	#if area != self:
		#return

func put_draggable(item:SellingItem, initial_position= global_position):
	pass
	
func remove_draggable(item:SellingItem):
	
	pass 
	
func can_put_draggable(item:SellingItem) -> bool:
	return false
