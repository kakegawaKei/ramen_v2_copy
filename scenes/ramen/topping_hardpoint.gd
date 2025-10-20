extends Node2D

var is_active = true
var do_loop = true
var has_topping = false

func add(topping:ToppingCard):
	$toppingSprite.texture = topping.data.texture
	$ind.visible = false
	do_loop = false
	has_topping = true
#func _ready():
	#call_deferred("loop")
	#
#func loop():
	#while do_loop:
		#$ind.modulate.a = 0.5
		#var tween = create_tween()
		#tween.tween_property($ind, "modulate:a", 1, GameSetting.aBeat*4)	
		#await tween.finished
		#tween = create_tween()
		#tween.tween_property($ind, "modulate:a", 0.5, GameSetting.aBeat*4)	
		#await tween.finished


func activate(v):
	
	var added = not is_active and v
	is_active = v
	visible = is_active
	if added:
		do_loop = false
		for i in range(6):
			$ind.modulate.a = 0
			var tween = create_tween()
			tween.tween_property($ind, "modulate:a", 1, GameSetting.aBeat*1)	
			await tween.finished
		#loop()
		
func finalize():
	if not has_topping:
		visible = false
