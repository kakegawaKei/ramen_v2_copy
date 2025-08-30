class_name ClickInfo
extends RefCounted
var button: int
var double_click: bool
var alt: bool
var shift: bool
var ctrl: bool
var meta: bool
var pressed: bool
var screen_pos: Vector2
var local_pos: Vector2
var timestamp: int

# 生の InputEvent を流さず、必要項目だけ詰めた ClickInfo を渡すとテストしやすく、将来差し替えも楽。
static func from_mouse_event(ev: InputEventMouseButton, local_pos: Vector2) -> ClickInfo:
	var ci := ClickInfo.new()
	ci.button = ev.button_index
	ci.double_click = ev.double_click
	ci.alt = ev.alt_pressed
	ci.shift = ev.shift_pressed
	ci.ctrl = ev.ctrl_pressed
	ci.meta = ev.meta_pressed
	ci.screen_pos = ev.position
	ci.local_pos = local_pos
	ci.timestamp = Time.get_ticks_msec()
	
	ci.pressed = ev.pressed
	return ci
