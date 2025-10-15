extends Node2D

var _bs
var base_score: int:
	set(v):
		$Score/b.text = str(v)
		_bs = v
	get():
		return _bs
var _s
var score: int:
	set(v):
		$Score/s.text = str(v)
		_s = v
	get():
		return _s
var _m
var mult: int:
	set(v):
		$Score/m.text = str(v) + "%"
		_m = v
	get():
		return _m
		
func _ready():
	EventBus.connect("kitchen__update_ramen", _on_kitchen__update_ramen)
	EventBus.connect("customer_incoming", _on_customer_incoming)
	base_score = 0
	score = 0
	mult = 100
	EventBus.connect("ramen_incoming", _on_ramen_incoming)
	EventBus.connect("ramen_exit", _on_ramen_exit)
	visible = false

func _on_ramen_incoming():
	visible = true
func _on_ramen_exit():
	visible = false
func _on_kitchen__update_ramen(ramen:Ramen):
	print_debug("_on_kitchen__update_ramen")
	draw_score(ramen)
	pass
	
var effect_icons:Dictionary[ToppingEffect, EffectIcon] = {}

func draw_score(ramen:Ramen):
	
	var t = create_tween()
	t.parallel().tween_property(self, "base_score",ramen.get_base_score(), GameSetting.aBeat)
	t.parallel().tween_property(self, "mult",int(ramen.score_mult_showing), GameSetting.aBeat)
	t.parallel().tween_property(self, "score",ramen.get_score(), GameSetting.aBeat)
	$ColorIcon.colors = GameState.play_area().get_next_color()
	
	$ToppingLimit.text = tr("num_addable_topping") + ":"  + str( GameState.play_area().num_playable_topping())

	for effect in GameState.play_area().stocked_effects:

		if effect in effect_icons:
			if  effect.duration == 0:
				_remove_effect(effect)
			else:
				effect_icons[effect].effect = effect	
		else:
			if  effect.duration == 0:
				break
				
			var icon  = load("res://scenes/card/effect_icon.tscn").instantiate()
			$efs.add_child(icon)
			effect_icons[effect] = icon
			effect_icons[effect].effect = effect
			icon.ashi=false
	_allocate_effect_icons()

func _allocate_effect_icons():
	var x = 0
	for ef in effect_icons:
		if not effect_icons[ef].visible:
			continue
		effect_icons[ef].position = Vector2(x,0)
		x += effect_icons[ef].width
	pass
	
func _remove_effect(ef):
	$efs.remove_child(effect_icons[ef])
	effect_icons[ef].queue_free()
	effect_icons.erase(ef)
	
func _on_customer_incoming(cd):
	print_debug("_on_customer_incoming")
	base_score = 0
	score = 0
	mult = 100
	
	$ColorIcon.colors = cd.colors
	$ToppingLimit.text = ""
	for e in effect_icons:
		_remove_effect(e)
		
	effect_icons = {}
