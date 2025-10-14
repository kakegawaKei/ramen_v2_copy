extends SkillList
class_name SkillManager

		
	
#func add_skill(s):
	#skills.append(s)
	#add_child(s)
	#s.global_position = global_position + Vector2(100,0) * (skills.size()-1)
	#
func _trigger(timing, card):
	for skill in skills:
		await skill.trigger(timing, card)
		
	return
		
# TRIGGER
func after_trash(card):
	print_debug("after_trash")
	
	await _trigger("after_trash", card)
	#for skill in skills:
		#hogehoge


func play_card(card,n):
	print_debug("trigger_play_card")
	await _trigger("card_plaied", card)
	
func just_before_card_play(card):
	print_debug("just_before_card_play")
	await _trigger("just_before_card_play", card)
	return
		

func customer_incoming():
	print_debug("customer_incoming")
	await _trigger("customer_incoming", null)
	
func customer_happy():
	print_debug("customer_happy")
	await _trigger("customer_happy", null)
func customer_unhappy():
	print_debug("customer_unhappy")
	await _trigger("customer_unhappy", null)
	
func after_draw(card):
	print_debug("after_draw")
	await _trigger("after_draw", card)

	
func calc_ramen_score_mult():
	print_debug("calc_ramen_score_mult")
	await _trigger("calc_ramen_score_mult", null)
	
func start_stage():
	print_debug("start_stage")
	await _trigger("start_stage", null)
