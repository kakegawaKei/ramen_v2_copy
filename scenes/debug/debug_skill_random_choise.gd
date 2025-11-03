extends Node2D

func _ready():
	
	var run = Run.new()
	GameState.set_run(run)
	run.init()
	
	var results = {}
	for i in range(1000):
		for skill_id in run.pick_skill_for_shop(3):
			if skill_id in results:
				results[skill_id] += 1
			else:
				results[skill_id] = 1
				
	print(results)
