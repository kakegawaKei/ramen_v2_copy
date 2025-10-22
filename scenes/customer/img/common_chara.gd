extends Node2D

func setup(img_idx):
	var randomaize_list = {"01":{"a":3,"b":3}, "02":{"a":3,"b":3},"03":{"a":3,"head":3}}
	var combined_list = {"03":{"head":"mouth"}}
	
	for element_name in randomaize_list[img_idx]:
		for c in self.find_child(element_name).get_children():
			c.visible = false
		var x = Util.random_choice_array(Array(range(1,randomaize_list[img_idx][element_name]+1)),GameState.rng)
		#x = 2
		self.find_child(element_name).find_child(str(x)).visible = true
		if img_idx in combined_list:
			if element_name in combined_list[img_idx]:
				for c in self.find_child(combined_list[img_idx][element_name]).get_children():
					c.visible = false
				self.find_child(combined_list[img_idx][element_name]).find_child(str(x)).visible = true

func show_idle_for_eat():
	if $ramen:
		$ramen.visible = true
	if $chara/ramen_tmp:
		$ramen_tmp.visible = true
	show_element("Larm","1")
	show_element("Rarm","1")

func eat():
	
	if $ramen_tmp:
		$ramen_tmp.visible = false
	show_element("Larm","2")
	show_element("Rarm","2")
	for i in range(3):
		show_element("Rarm","3")
		$mouth.visible = true
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		show_element("Rarm","2")
		$mouth.visible = false
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
	show_idle_for_eat()
	
	
func show_element(x1,x2):
	var tgt = find_child(x1).find_child(x2)
	
	if not tgt:
		return
	
	for c in find_child(x1).get_children():
		c.visible = false
	tgt.visible = true
