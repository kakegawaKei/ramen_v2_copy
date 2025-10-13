extends Area2D
class_name EffectIcon

var ashi: bool # 不使用


var _dur = 0
var width:
	get():
		return (180 + 45 * _dur) * transform.get_scale().x
		
		
var effect:ToppingEffect:
	set(ef):
		$x2.visible = false
		ef = ef as ToppingEffect
		ef.icon = self
		match ef.effect_id:
			"ef_wild":
				$wild.visible = true
			"ef_additional_play":
				if ef.scale == 1:
					$add1.visible = true
				if ef.scale == 2:
					$add2.visible = true
			"ef_change_next_color":
				$ColorIcon.visible = true
				$ColorIcon.colors = ef.colors
				draw_dur(ef.duration)
			"ef_multiply":
				$x2.visible = true
				draw_dur(ef.duration)
			"ef_stopper":
				$stop.visible = true
				

func draw_dur(dur):
	for i in [1,2,3]:
		if dur >= i:
			find_child("dur"+str(i)).visible = true
	_dur = dur
	$waku2.visible = false

func anime_activate():
	var s = scale
	var t = create_tween()
	z_index += 1
	await t.tween_property(self, "scale",s*1.2, GameSetting.effect_duration/4).finished
	
	z_index -=1
	scale = s
	#await get_tree().create_timer(GameSetting.effect_duration/2).timeout
	return

var _saved_layer = collision_layer
func onoff(flag):
	#print_debug(flag)
	# 一時的に物理ヒットさせない
	
	if flag:
		collision_layer = _saved_layer
	else:
		collision_layer = 0
	#for effect in effects:
		#effect.onnoff(flag)
	for ef in [$ef1,$ef2]:
		if ef:
			ef.onoff(flag)
