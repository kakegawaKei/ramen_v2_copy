extends Node2D

var img_idx
func setup(img_idx):
	if img_idx == GameSetting.img_idx_yura_glass_on:
		$"eating/glass/2".visible = true
		$"eating/glass/1".visible = false
		$"waiting/glass/2".visible = true
		$"waiting/glass/1".visible = false
	else:
		$"eating/glass/1".visible = true
		$"eating/glass/2".visible = false
		$"waiting/glass/1".visible = true
		$"waiting/glass/2".visible = false
		
		$waiting/face_serious.visible = true
	self.img_idx = img_idx
		

func show_idle_for_eat():
	$ramen.visible = true
	$waiting/eye_below.visible = true
	if $chara/ramen_tmp:
		$ramen_tmp.visible = true
	show_element("eating","Larm","1")
	show_element("eating","Rarm","1")
	
	$waiting.visible = true
	$eating.visible = false

func eat():
	$ramen.visible = true
	$waiting.visible = false
	$eating.visible = true
	$eating/eye_below.visible = true
	
	if $ramen_tmp:
		$ramen_tmp.visible = false
	show_element("eating","Larm","2")
	show_element("eating","Rarm","2")
	for i in range(3):
		show_element("eating","Rarm","3")
		$eating/mouth.visible = true
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		show_element("eating","Rarm","2")
		$eating/mouth.visible = false
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
	show_idle_for_eat()
	
	
func surprice():
	$waiting.visible = true
	$eating.visible = false
	$waiting/eye_below.visible = false
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	$surprice.visible = true
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	show_element("waiting","Larm","2")
	$waiting/face_serious.visible = true
	$"waiting/glass/1".visible = true
	$"waiting/glass/2".visible = false
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	show_element("waiting","Larm","1")

	
func show_element(x0,x1,x2):
	var tgt = find_child(x0).find_child(x1).find_child(x2)
	
	if not tgt:
		return
	
	for c in find_child(x0).find_child(x1).get_children():
		c.visible = false
	tgt.visible = true
