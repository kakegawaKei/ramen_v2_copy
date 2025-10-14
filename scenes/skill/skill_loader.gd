class_name SkillLoader
extends RefCounted


var data_table

var skill_scene = preload("res://scenes/skill/skill.tscn")
	
var textures:Dictionary[String,Texture2D]= {}
var is_init = false

func init():
	is_init = true
	data_table = JSON.parse_string(FileAccess.get_file_as_string("res://data/run/skill.json"))

func create_skill(skill_id:String):
	if not is_init:
		init()
		
	var data = data_table[skill_id]
	var product = skill_scene.instantiate() as Skill

	product.skill_id = data["skill_id"]
	product.skill_name = data["skill_name"]
	product.halt_timing = _fetch(data,"activate_timing")
	
	product.halt_timing = _fetch(data,"halt_timing")
	product.halt_reboot_timing = _fetch(data,"halt_reboot_timing")
	product.count_down_timing = _fetch(data,"count_down_timing")
	product.count_donw_steps = _fetch(data,"count_donw_steps",0)
	product.desc = _fetch(data,"desc")
	
	product.condition_id = _fetch(data,"condition_id")
	product.m = _fetch(data,"m",0)
	product.effect_id = _fetch(data,"effect_id")
	product.x = _fetch(data,"x",1)
	product.halt_condition_id = _fetch(data,"halt_condition_id")
	product.halt_m = _fetch(data,"halt_m")
	product.a = _fetch(data,"a",0)
	product.max_lv = _fetch(data,"max_lv",1)
	
	product.not_for_sale = _fetch(data,"not_for_sale",false)
	product.skill_remove_fee = _fetch(data,"skill_remove_fee",0)
	
	product.lv = 1
	#product.skill_icon = _fetch(skill_icon,"x")
	product.init()
	
	return product
	
	
func _fetch(data,key, default= null):
	if key in data:
		return data[key]
	return default

func is_not_for_sale(skill_id):
	return _fetch(data_table[skill_id],"not_for_sale",false)
