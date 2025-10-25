extends Label

var orig 
func _ready():
	EventBus.skill_added.connect(_on_skill_added)
	EventBus.skill_removed.connect(_on_skill_removed)
	EventBus.skill_updated.connect(_on_skill_updated)
	orig = text
	
	call_deferred("upd")
	
func _on_skill_added(skill_id):
	upd()
func _on_skill_removed(skill_id):
	upd()
func _on_skill_updated(skill_id):
	upd()
	
func upd():
	var x = GameState.run.skill_id_list.size()
	var y = GameState.run.get_max_skill_num()
	text = orig.replace("{x}",str(x)).replace("{y}",str(y))
