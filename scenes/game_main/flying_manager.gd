extends Node2D


func _ready():
	EventBus.fly_to.connect(_on_fly_to)
	EventBus.fly_to_position.connect(_on_fly_to_position)


func _on_fly_to(sprite, destination:String, duration:float):
	sprite = sprite as Node
	print_debug("_on_fly_to ",sprite," ",destination," ", duration,sprite.global_position)
	var destination_node = find_child(destination)
	if not destination_node:
		print_debug("no_such_destination_node ",destination)
		
	var gp  =sprite.global_position
	if sprite.get_parent():
		sprite.get_parent().remove_child(sprite)
	add_child(sprite)
	sprite.global_position = gp
	sprite.visible = true
	sprite.z_index = 1500
	var tween = create_tween()
	tween.tween_property(sprite, "global_position", destination_node.global_position, duration)
	await tween.finished
	sprite.queue_free()

func _on_fly_to_position(sprite, destination:Vector2, duration:float):
	
	
	add_child(sprite)
	sprite.z_index += 100
	var tween = create_tween()
	tween.tween_property(sprite, "global_position", destination, duration)
	await tween.finished
	sprite.queue_free()
