extends Node2D
class_name SkillManager

var skills = []

func init():
	var s = load("res://scenes/skill/skill.tscn").instantiate()
	s.init()
	add_skill(s)
	
func add_skill(s):
	skills.append(s)
	add_child(s)
	s.global_position = global_position + Vector2(100,0) * (skills.size()-1)
	
func _trigger(timing, card, given_n = 0):
	for skill in skills:
		skill.trigger(timing, card, given_n)
		
		
# TRIGGER
func after_trash(card):
	print_debug("after_trash")
	
	_trigger("after_trash", card)
	#for skill in skills:
		#hogehoge


func play_card(card,n):
	print_debug("trigger_play_card")
	
	_trigger("play_after_nth_card", card,n)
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
	_trigger("customer_unhappy", null)
	
func start_stage():
	print_debug("start_stage")
	_trigger("start_stage", null)
