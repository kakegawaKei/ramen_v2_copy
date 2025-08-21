extends Node2D

func _ready():
	call_deferred("main")
func main():
	while true:
		$NumberIndicator.set_number(123,1)
		 
		await get_tree().create_timer(GameSetting.aBeat*4).timeout
		$NumberIndicator.set_number(123)
		await get_tree().create_timer(GameSetting.aBeat*4).timeout
