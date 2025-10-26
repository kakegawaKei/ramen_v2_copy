extends Label

var title_orig
func _ready():
	call_deferred("loop")
	title_orig = text
	
func loop():
	
	var idx = 0
	var chars = ["/","-","\\","|"]
	while get_tree():
		text = title_orig.replace("*",chars[idx])
		idx += 1
		idx %= chars.size()
		await get_tree().create_timer(GameSetting.aBeat).timeout
		
