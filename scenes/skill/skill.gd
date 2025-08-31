extends Node
class_name Skill

var activate_timing
var count_down_timing

var count_donw_steps
var count_down_timer
var skill_effect_id
var effect_params = {}



func init():
	activate_timing = "after_trash"
	count_down_timing = "after_trash"
	
	count_donw_steps = 3
	count_down_timer = count_donw_steps
	
	skill_effect_id = "give_score_bonus_to_card"

func trigger(timing, trigger_card:ToppingCard):
	
	if timing == count_down_timing:
		count_down_timer -= 1
	
	if count_down_timer == 0 or count_donw_steps == 0:
		skill_activate(trigger_card)
	

func skill_activate(trigger_card:ToppingCard):
	pass
	match skill_effect_id:
		"give_score_bonus_to_card":
			trigger_card.add_score_bonus(1)
