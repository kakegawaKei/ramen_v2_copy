extends Node2D
class_name SkillList

var skills = []
var latest_added_skill_id
func _ready():
	EventBus.skill_added.connect(_on_skill_added)
	EventBus.skill_removed.connect(_on_skill_removed)
	EventBus.skill_updated.connect(_on_skill_updated)
	
func _on_skill_added(skill_id):
	latest_added_skill_id = skill_id
	cleanup()
	init()
	latest_added_skill_id = null
	
func _on_skill_removed(skill_id):
	cleanup()
	init()
func _on_skill_updated(skill_id):
	cleanup()
	init()
	
func init():
	for si  in GameState.run.skill_id_list:
		var s = Loader.skill_loader.create_skill(si)
		s.lv = GameState.run.skill_id_list[si]
		add_skill(s)
		
	
func add_skill(s):
	skills.append(s)
	add_child(s)
	s.global_position = global_position + Vector2(125,0) * (skills.size()-1)
	
func remove_skill(s):
	skills.erase(s)
	remove_child(s)
	
func cleanup():
	for skill in skills:
		remove_child(skill)
	skills = []
	
