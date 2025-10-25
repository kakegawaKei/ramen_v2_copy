extends Area2D
class_name EffectIcon

var ashi: bool # 不使用


var _dur = 0
var width:
	get():
		return (50 + 10 * _dur) * transform.get_scale().x
		
		
var _effect
var effect:ToppingEffect:
	set(ef):
		$x2.visible = false
		ef = ef as ToppingEffect
		ef.icon = self
		_effect = ef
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
	get():
		return _effect
				

	
func draw_dur(dur):
	for i in [1,2,3]:
		if dur >= i:
			find_child("dur"+str(i)).visible = true
		else:
			find_child("dur"+str(i)).visible = false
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


func get_desc(one_lv_up = false):
	if not effect:
		return ""
	var desc_f =  tr("desc_"+effect.effect_id) as String
	desc_f = desc_f.replace("{dur}", str(effect.duration))
	desc_f = desc_f.replace("{scale}", str(effect.scale))
	return desc_f

func overlay_show():
	overlay_pos_align()
	if not effect:
		return
	
	$OverlayWindow.text = get_desc()
	$OverlayWindow.visible=true
	EventBus.show_overlay_effect_icon.emit()
func overlay_hide():
	$OverlayWindow.visible=false
	
func overlay_pos_align():
	
	if global_position.x <= GameSetting.world_width / 4 * 1:
		$OverlayWindow.global_position = $OverlayPoint2.global_position
		
