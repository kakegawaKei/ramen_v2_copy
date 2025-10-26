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
	EventBus.connect("ramen_effect_added", _on_ramen_effect_added)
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
	
	$ColorIcon.colors = GameState.play_area().get_next_color()
	
	$ToppingLimit.text = tr("num_addable_topping") + ":"  + str( GameState.play_area().num_playable_topping())

	
	await get_tree().create_timer(GameSetting.aBeat/2).timeout
	if not ramen:
		return
	var t = create_tween()
	var bs_delta = ramen.get_base_score() - _bs
	var dur = GameSetting.aBeat
	if bs_delta < 5:
		dur = 0
	t.parallel().tween_property(self, "base_score",ramen.get_base_score(), dur)
	t.parallel().tween_property(self, "mult",int(ramen.score_mult_showing), dur)
	t.parallel().tween_property(self, "score",ramen.get_score(), dur)
	
func _on_ramen_effect_added(ramen):
	for effect in GameState.play_area().stocked_effects:

		if effect not in effect_icons:
				
			var icon  = load("res://scenes/card/effect_icon.tscn").instantiate()
			$efs.add_child(icon)
			effect_icons[effect] = icon
			effect_icons[effect].effect = effect
			print_debug("indicator effect added,",effect)
		
	_allocate_effect_icons()
	
func _allocate_effect_icons():
	var x = 0
	for ef in GameState.play_area().stocked_effects:
		if ef not in effect_icons:
			continue
		if not effect_icons[ef].visible:
			continue
		effect_icons[ef].position = Vector2(x,0)
		x += effect_icons[ef].width
	pass
	
func _remove_effect(ef):
	$efs.remove_child(effect_icons[ef])
	effect_icons[ef].queue_free()
	#effect_icons.erase(ef)
	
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
