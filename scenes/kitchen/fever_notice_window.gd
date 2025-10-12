extends Node2D

func _ready():
	EventBus.start_fever.connect(pop)
func pop():
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	visible =  true
	$neko1.visible = false
	for i in range(5):	
		$RichTextLabel.visible_characters = i
		await get_tree().create_timer(GameSetting.aBeat*1).timeout

	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	$neko1.visible = true		
	

	await get_tree().create_timer(GameSetting.aBeat*4).timeout
	visible =  false
