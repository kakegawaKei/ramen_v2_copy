class_name Customer
extends Node2D

var data:CustomerData
var img

func _ready():
	call_deferred("switch_img")
	
func switch_img():
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	$shilet.visible = false
	
	$chara.visible = true
	
func set_data(d:CustomerData):
	data = d
	create_img(d.img_idx)

func show_happy():
	await(_show_react($eval/smile))
func show_tip():
	await(_show_react($eval/jd))
	
func _show_react(item):
	item.visible = true
	var v = item.position
	item.position += Vector2(0,50)
	var tween = create_tween()
	tween.tween_property(item,"position",v,GameSetting.aBeat)
	await tween.finished
	
func happy_sprite():
	return $eval/smile
	
func tip_sprite():
	return $eval/jd


func create_img(img_idx):
	#var list = {"01":10,"02":30,"03":20}
	
	var path = img_idx
	if img_idx == GameSetting.img_idx_yura_glass_on:
		path = "yura"
	var chara = load("res://scenes/customer/img/"+path+".tscn").instantiate()
	chara.setup(img_idx)
			
	
	add_child(chara)
	chara.visible = false
	img = chara

func show_ramen():
	img.show_idle_for_eat()

	
func eat(n):
	await img.eat(n)
