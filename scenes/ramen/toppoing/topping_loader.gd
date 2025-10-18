class_name ToppingLoader
extends RefCounted


var topping_data

var topping_card_scene = preload("res://scenes/card/topping_card.tscn")
var topping_textures = {}
var is_init = false
	
var textures:Dictionary[String,Texture2D]= {}

func init():
	is_init = true
	topping_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/ramen/topping.json"))

func create_topping_data(topping_id:String):
	if not is_init:
		init()
		
	var product = ToppingData.new()

	if "color" in 	topping_data[topping_id]:
		var c =  topping_data[topping_id]["color"]
		if c not in GameSetting.topping_colors:
			push_error("no such color ", c, " in ", topping_id)
			return null	
		product.colors = [c]
	else:
		product.colors = []

	product.rarity = topping_data[topping_id]["rarity"]
	product.score = topping_data[topping_id]["score"]
	#product.category = topping_data[topping_id]["category"]
	
	product.topping_id = topping_id
	product.topping_name = topping_data[topping_id]["parts_name"]
	product.prefix = topping_data[topping_id]["prefix"]
	product.short_name = topping_data[topping_id]["short_name"]

	if "img" not in topping_data[topping_id]:
		#product.texture = textures["nori.png"] 
		pass
	else:
		if not topping_data[topping_id]["img"] in textures:
			load_texture(topping_data[topping_id]["img"])
		product.texture = textures[topping_data[topping_id]["img"]] 
	
	if "effect_id" in topping_data[topping_id]:
		var effect_id = topping_data[topping_id]["effect_id"]
		var scale = _fetch(topping_data[topping_id],"scale",0)
		var duration = _fetch(topping_data[topping_id],"duration",0)
		product.add_topping_effect(ToppingEffect.create(effect_id, scale,duration))
		
	if "effect_id_2" in topping_data[topping_id]:
		var effect_id = topping_data[topping_id]["effect_id_2"]
		var scale = _fetch(topping_data[topping_id],"scale_2",0)
		var duration = _fetch(topping_data[topping_id],"duration_2",0)
		product.add_topping_effect(ToppingEffect.create(effect_id, scale,duration))
	return product
	
	

func create_topping_card(topping_id:String) -> ToppingCard:
	var data = create_topping_data(topping_id)
	var product = topping_card_scene.instantiate()
	product.set_data(data)
	
	return product
	
func load_texture(file_name):
	textures[file_name] = load("res://assets/my_assets/images/topping/"+file_name) as Texture2D

	
func _fetch(data,key, default= null):
	if key in data:
		return data[key]
	return default
