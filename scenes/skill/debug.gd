extends SkillList

func _ready():
	for skill_id in Loader.skill_loader.data_table:
		add_skill(Loader.skill_loader.create_skill(skill_id))

func add_skill(s):
	skills.append(s)
	add_child(s)
	var x = (skills.size()-1) % 10
	var y = floori((skills.size()-1) / 10)
	s.global_position = global_position + Vector2(125*x,125*y) 	
