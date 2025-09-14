extends Area2D
class_name EffectIcon

@export var ashi: bool:
	set(b):
		$ashi.visible = b

var _dur = 0
var width:
	get():
		return (160 + 45 * _dur) * transform.get_scale().x
		
		
var effect:ToppingEffect:
	set(ef):
		$x2.visible = false
		ef = ef as ToppingEffect
		match ef.effect_id:
			"ef_wild":
				$wild.visible = true
			"ef_additional_play":
				if ef.scale == 1:
					$add1.visible = true
				if ef.scale == 2:
					$add2.visible = true
			"ef_change_next_coulor":
				$ColorIcon.visible = true
				$ColorIcon.colors = ef.colors
				draw_dur(ef.duration)
			"ef_multiply":
				$x2.visible = true
				draw_dur(ef.duration)
				
				

func draw_dur(dur):
	for i in [1,2,3]:
		if dur >= i:
			find_child("dur"+str(i)).visible = true
	_dur = dur
