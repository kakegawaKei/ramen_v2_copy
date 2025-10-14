class_name Card
extends Area2D

enum Type {TOPPING,CUSTOMER,NONE}

var type = Type.NONE

var is_selectable = true
var place :CardPlace
var is_moving = false
var lock_for_drag = true
var moving_duration = GameSetting.aBeat
func _ready():	
	type = Type.TOPPING

func selectable(v):
	is_selectable = v
	if $Selectable:
		$Selectable.visible = not is_selectable
	
func move_to(v, duration = -1):
	if duration == -1:
		duration = moving_duration
	is_moving = true
	if duration != 0:
		var tween = create_tween() 
		tween.set_parallel()
		tween.tween_property(self, "global_position", v, duration)
	else:
		global_position = v
	await get_tree().create_timer(duration).timeout
	is_moving = false
