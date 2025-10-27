class_name Card
extends Area2D

enum Type {TOPPING,CUSTOMER,NONE}

var type = Type.NONE

var is_selectable = true
var place :CardPlace
var is_moving = false
var lock_for_drag = true
var lock_for_move = false
func _ready():	
	type = Type.TOPPING

func selectable(v):
	is_selectable = v
	if $Selectable:
		$Selectable.visible = not is_selectable
	
func move_to(v, duration = -1, rotation = 0):
	if is_moving:
		return
	if lock_for_move:
		return
	if duration == -1:
		duration = GameSetting.aBeat
	is_moving = true
	if duration != 0:
		
		var a = (v-global_position).length()/ 1000 
		var tween = create_tween() 
		#tween.set_parallel()
		#tween.set_trans(Tween.TransitionType.TRANS_LINEAR)
		await tween.tween_property(self, "global_position", v, duration*a).finished
	else:
		global_position = v
	self.rotation = rotation
	is_moving = false
