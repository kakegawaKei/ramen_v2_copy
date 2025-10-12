extends Node2D


func _ready():
	EventBus.fly_to.connect(_on_fly_to)


func _on_fly_to(sprite:Node2D, destination:String, duration:float):
	
	var destination_node = find_child(destination)
	if not destination_node:
		print_debug("no_such_destination_node ",destination)
		
	add_child(sprite)
	var tween = create_tween()
	tween.tween_property(sprite, "global_position", destination_node.global_position, duration)
	await tween.finished
	sprite.queue_free()
