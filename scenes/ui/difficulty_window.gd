extends Node2D

var sliders

var normal_costomer_modifier
var boss_mult
var yura_boss_mult
var initial_cash

func _ready():
	call_deferred("init")
	sliders = [%cust,%boss,%yura,%cash]
	for slider in sliders:
		slider.find_child("HSlider").drag_ended.connect(__on_drag_ended(slider))
		
	%button_default.button_down.connect(_on_button_default)
	%button_apply.button_down.connect(_on_button_apply)
	%button_reject.button_down.connect(_on_button_reject)

func _on_button_default():
	normal_costomer_modifier = GameSetting.normal_costomer_modifier_default
	boss_mult = GameSetting.boss_mult_default
	yura_boss_mult = GameSetting.yura_boss_mult_default	
	initial_cash = GameSetting.initial_cash_default
	for slider in sliders:
		load_setting(slider)
	
func _on_button_apply():
	GameSetting.normal_costomer_modifier = normal_costomer_modifier
	GameSetting.boss_mult = boss_mult
	GameSetting.yura_boss_mult = yura_boss_mult
	GameSetting.initial_cash = initial_cash
	GameSetting.save()
	queue_free()
	
func _on_button_reject():
	queue_free()

func init():
	normal_costomer_modifier = GameSetting.normal_costomer_modifier	
	boss_mult = GameSetting.boss_mult	
	yura_boss_mult = GameSetting.yura_boss_mult	
	initial_cash = GameSetting.initial_cash	
	for slider in sliders:
		load_setting(slider)
		
func load_setting(slider):
	var x = 0
	if slider == %cust:
		x = normal_costomer_modifier	

	elif slider == %boss:
		x = boss_mult
	elif slider == %yura:
		x = yura_boss_mult
	elif slider == %cash:
		x = initial_cash
		
	slider.find_child("HSlider").value = x
	slider.find_child("Label2").text = str(x)

func __on_drag_ended(slider):

	var lambda = func _on_drag_ended(value_changed):
		var x = slider.find_child("HSlider").value
		if slider == %cust:
			normal_costomer_modifier = x
		elif slider == %boss:
			boss_mult = x
		elif slider == %yura:
			yura_boss_mult = x
		elif slider == %cash:
			initial_cash = x
		slider.find_child("Label2").text = str(x)
			
	return lambda
