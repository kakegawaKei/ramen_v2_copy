extends Node2D
class_name SkillManager

var skills = []

func _ready():
	EventBus.skill_added.connect(_on_skill_added)
	EventBus.skill_removed.connect(_on_skill_removed)
	
func _on_skill_added(skill_id):
	for skill in skills:
		remove_child(skill)
	skills = []
	init()
func _on_skill_removed(skill_id):
	for skill in skills:
		remove_child(skill)
	skills = []
	init()
	
func init():
	for si  in GameState.run.skill_id_list:
		var s = Loader.skill_loader.create_skill(si)
		s.lv = GameState.run.skill_id_list[si]
		add_skill(s)
		
	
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
