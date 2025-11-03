extends Node2D

var _colors
var colors:
	set(cs):
		
		for c in GameSetting.topping_colors:
			find_child(c).visible = false
		$all.visible = false
		
	
		_colors = cs
		if cs.size()==1:
			find_child(cs[0]).visible = true
		elif cs.size()>1:
			$all.visible = true

var overlay_window

@export var overlay_active = true

func _notification(what):
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		overlay_hide()
		
func overlay_show():
	if not visible or not overlay_active:
		return
	if not _colors:
		return
	if not overlay_window:
		overlay_window = load("res://scenes/card/color_icon_overlay.tscn").instantiate()
		
		add_child(overlay_window)
		overlay_window.scale = Vector2(1.0,1.0)/self.scale
		overlay_window.global_position = $overlay_pos.global_position
	
	var text = ""
	if _colors.size() == 1:
		text = tr("desc_color_"+_colors[0])
	else:
		text = tr("desc_color_aa")
	overlay_window.find_child("Label").text = text
	overlay_window.visible = true
	
	
func overlay_hide():
	if overlay_window:
		overlay_window.visible = false
	
