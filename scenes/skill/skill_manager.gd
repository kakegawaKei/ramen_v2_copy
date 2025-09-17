extends Node2D
class_name SkillManager

var skills = []

func init():
	#var s = Loader.skill_loader.create_skill("s_good_stuff")
	#s.lv = 3
	#add_skill(s)
	pass
	
func add_skill(s):
	skills.append(s)
	add_child(s)
	s.global_position = global_position + Vector2(100,0) * (skills.size()-1)
	
func _trigger(timing, card):
	for skill in skills:
		skill.trigger(timing, card)
		
		
# TRIGGER
func after_trash(card):
	print_debug("after_trash")
	
	_trigger("after_trash", card)
	#for skill in skills:
		#hogehoge


func play_card(card,n):
	print_debug("trigger_play_card")
	_trigger("card_plaied", card)
		
		

func customer_incoming():
	print_debug("customer_incoming")
	_trigger("customer_incoming", null)
	
func customer_happy():
	print_debug("customer_happy")
	_trigger("customer_happy", null)
func customer_unhappy():
	print_debug("customer_unhappy")
	_trigger("customer_unhappy", null)
	
func after_draw(card):
	print_debug("after_draw")
	_trigger("after_draw", card)

	
func calc_ramen_score_mult():
	print_debug("calc_ramen_score_mult")
	_trigger("calc_ramen_score_mult", null)
	
func start_stage():
	print_debug("start_stage")
	_trigger("start_stage", null)
