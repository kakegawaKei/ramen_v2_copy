extends Node2D


func _ready():
	EventBus.start_fever.connect(_on_start_fever)
	EventBus.game_state_change.connect(_on_game_state_change)
	visible = false
	$SerifBoxMini.visible = false
	$SerifBox.visible = false


func _on_start_fever():
	do_gj()
	
func do_gj():
	visible = true
	$gj.visible = true
	
	await get_tree().create_timer(GameSetting.aBeat*5).timeout
	
	$gj.visible = false
	visible = false
	
func _on_game_state_change(state):
	match state:
		GameState.State.INTERMISSION:
			visible = true
			var serif = Util.random_choice_array(["nekosan_shop_incoming1","nekosan_shop_incoming2","nekosan_shop_incoming3"])
			await get_tree().create_timer(GameSetting.aBeat*6).timeout
			say("[nekosan]",serif)
		_:
			visible = false

func say(speaker,serif):
	var sb
	if GameState.state == GameState.State.INTERMISSION:
		sb = $SerifBoxMini
	else:
		sb = $SerifBox
	sb.visible = true
	sb.add_comment(speaker)
	sb.add_comment("",true)
	sb.add_comment(serif,true)
	await get_tree().create_timer(GameSetting.aBeat*8).timeout
	sb.visible = false
	
