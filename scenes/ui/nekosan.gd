extends Node2D


func _ready():
	EventBus.start_fever.connect(_on_start_fever)
	EventBus.game_state_change.connect(_on_game_state_change)
	visible = false
	$SerifBoxMini.visible = false
	$SerifBox.visible = false

	EventBus.cash_update.connect(_on_cash_update)
	EventBus.pointer_hold_item.connect(_on_pointer_hold_item)
	EventBus.pointer_release_item.connect(_on_pointer_release_item)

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
			await get_tree().create_timer(GameSetting.aBeat*4).timeout
			say("[nekosan]",serif)
		_:
			visible = false

var facial_priority = 0 
func face(target,priority):
	if priority < facial_priority:
		return
	facial_priority = priority
	
	for sprite in $face.get_children():
		sprite.visible =  sprite.name == target
		
func say(speaker,serif):
	var sb
	if GameState.state == GameState.State.INTERMISSION:
		sb = $SerifBoxMini
		sb.visible = true
		sb.add_comment(serif)
	else:
		sb = $SerifBox
		sb.visible = true
		sb.add_comment(speaker)
		sb.add_comment(serif,true)
	await get_tree().create_timer(GameSetting.aBeat*8).timeout
	sb.visible = false
	return
	
func _on_cash_update(delta):
	if GameState.state == GameState.State.INTERMISSION:
		var serif = Util.random_choice_array(["nekosan_shop_maido"])
		face("money",1)
		await say("[nekosan]",serif)
		face("normal",1)

# User guidance
func _on_pointer_hold_item(item):
	if is_instance_of(item,SellingItem): 
		face("money",0)
	
func _on_pointer_release_item(item):
	face("normal",0)
