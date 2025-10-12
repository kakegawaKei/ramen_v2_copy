extends Node2D


var data:CustomerData

func _ready():
	EventBus.start_fever.connect(_on_start_fever)
	

func set_data(cd):
	data = cd
	$crown.visible = data.is_boss
	$ColorIcon.colors = data.colors
	$ColorIcon.visible = false
	$nazo.visible = true

func set_review(is_sucesseed):
	$ColorIcon.visible = false
	$nazo.visible = false
	
	$hart.visible = is_sucesseed
	$nonhart.visible = not is_sucesseed
	
func show_color():
	$ColorIcon.visible = true
	$nazo.visible = false

func _on_start_fever():
	if not data:
		return 
	$ColorIcon.colors = data.colors
	
	var tween = create_tween()
	tween.tween_property($nazo, "rotation", PI, GameSetting.aBeat/2)
	tween.parallel().tween_property($nazo, "scale", Vector2(0,0), GameSetting.aBeat/2)
	
	
	await get_tree().create_timer(GameSetting.aBeat).timeout

	var s = $ColorIcon.scale
	$ColorIcon.scale =  Vector2(0,0)
	$ColorIcon.rotation =  -PI
	show_color()
	
	tween = create_tween()
	tween.tween_property($ColorIcon, "rotation", 0, GameSetting.aBeat/2)
	tween.parallel().tween_property($ColorIcon, "scale",s, GameSetting.aBeat/2)
