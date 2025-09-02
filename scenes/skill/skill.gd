extends Node2D
class_name Skill

var activate_timing
var count_down_timing

var count_donw_steps
var count_down_timer
var skill_effect_id
var effect_params = {}
var skill_id


func init():
	activate_timing = "after_trash"
	count_down_timing = "after_trash"
	
	count_donw_steps = 3
	count_down_timer = count_donw_steps
	
	skill_effect_id = "give_score_bonus_to_card"
	
	if count_donw_steps == 0:
		$CountDown.visible = false
	else:
		$CountDown.visible = true
		$CountDown.text = str(count_down_timer)
	$activated.visible = false
	

func trigger(timing, trigger_card:ToppingCard):
	
	if timing == count_down_timing:
		count_down_timer -= 1
		
		$CountDown.text = str(count_down_timer)
	
	if count_down_timer == 0 or count_donw_steps == 0:
		skill_activate(trigger_card)
		$CountDown.text = str(count_down_timer)
		count_down_timer = count_donw_steps
	

func skill_activate(trigger_card:ToppingCard):
	pass
	$activated.visible = true
	await get_tree().create_timer(GameSetting.aBeat/4).timeout
	$activated.visible = false
	match skill_effect_id:
		"give_score_bonus_to_card":
			trigger_card.add_score_bonus(1)
