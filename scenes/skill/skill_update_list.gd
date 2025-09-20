extends SkillList

var supdb_scene = preload("res://scenes/skill/skill_update_button.tscn")
var buttons = []

func add_skill(s:Skill):
	super.add_skill(s)

	s.global_position + Vector2(0,70)
	if s.lv < s.max_lv:
		var b = supdb_scene.instantiate()
		add_child(b)
		b.set_skill(s)
		b.global_position = s.global_position + Vector2(0,70)
		buttons.append(b)

func cleanup():
	super.cleanup()
	for b in buttons:
		remove_child(b)
	buttons = []
