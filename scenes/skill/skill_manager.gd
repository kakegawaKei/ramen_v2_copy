extends Node2D
class_name SkillManager

var skills = []

func init():
	var s = load("res://scenes/skill/skill.tscn").instantiate()
	s.init()
	add_skill(s)
	
func after_trash(card):
	print_debug("after_trash")
	
	trigger("after_trash", card)
	#for skill in skills:
		#hogehoge
		

func trigger(timing, card):
	for skill in skills:
		skill.trigger(timing, card)

func add_skill(s):
	skills.append(s)
	add_child(s)
	s.global_position = global_position + Vector2(100,0) * (skills.size()-1)
