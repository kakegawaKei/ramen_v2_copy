extends Node
class_name SkillManager

var skills = []

func init():
	var s = Skill.new()
	s.init()
	skills.append(s)
	
	
func after_trash(card):
	print_debug("after_trash")
	
	trigger("after_trash", card)
	#for skill in skills:
		#hogehoge
		

func trigger(timing, card):
	for skill in skills:
		skill.trigger(timing, card)
