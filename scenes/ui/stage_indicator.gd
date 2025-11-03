extends Node2D

@onready var cash = $cash
@onready var forcast = $forcast
@onready var review = $review
var cfi_array = []

var _ic = 0
var indicated_cash:
	set(x):
		_ic = x
		$cash/b/val.text = str(int(_ic))
	get():
		return _ic
func _ready():

	for w in [cash,forcast,review]:
		w.visible = false
	EventBus.stage_ui_setup.connect(_on_stage_ui_setup)
	EventBus.stage_score_updated.connect(_on_stage_score_updated)
	EventBus.cash_update.connect(_on_cash_update)
#
	EventBus.customer_approaching.connect(_on_customer_approaching)
	EventBus.start_fever.connect(_on_start_fever)
	EventBus.customer_incoming.connect(_on_customer_incoming)

func _on_stage_score_updated(stage:Stage, key:String, delta):
	if key != "fever_lv":
		return
		
	var flv = GameState.stage.fever_lv
	for i in range(1,6):
		if i <= flv:
			$review.find_child("hart"+str(i)).find_child("on").visible = true
			$review.find_child("hart"+str(i)).find_child("off").visible = false
		else:
			$review.find_child("hart"+str(i)).find_child("off").visible = true
			$review.find_child("hart"+str(i)).find_child("on").visible = false
			
	
var cfi = preload("res://scenes/ui/customer_forcast_indiator.tscn")
func initialize():
	for w in [cash,forcast,review]:
		await get_tree().create_timer(GameSetting.aBeat/2).timeout
		var orig = w.global_position
		w.visible = true
		w.global_position += Vector2(0,100)
		var tween = create_tween()
		tween.tween_property(w, "global_position", orig, GameSetting.aBeat/4)
	
	
	await get_tree().create_timer(GameSetting.aBeat/2).timeout
	indicated_cash = GameState.run.cash
	_on_stage_score_updated(null,"fever_lv",0)
	
	$cash/day.text = $cash/day.text.replace("{x}", str(GameState.run.stage_idx))
	$cash/day2.text = $cash/day2.text.replace("{x}", str(GameState.run.last_stage_idx))
	for c in GameState.stage.customer_data_queue:
		var ind = cfi.instantiate()
		$forcast.add_child(ind)
		ind.set_data(c)
		cfi_array.append(ind)
	_align_cfi(true)
	if cfi_array.size()>= 1:
		cfi_array[0].show_color()
	
	#
	
	#
func _on_customer_incoming(cd):
	if _running__on_customer_approaching:
		return
	var remove_target
	for cfi in cfi_array:
		if cfi.data == cd:
			remove_target = cfi
			break
			
	if remove_target:
			
		cfi_array.erase(remove_target)
		remove_target.get_parent().remove_child(remove_target)
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		await _align_cfi()
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		if cfi_array.size()>= 1:
			cfi_array[0].show_color()
			
var _running__on_customer_approaching = false
func _on_customer_approaching(cd):
	_running__on_customer_approaching = true
	var remove_target
	for cfi in cfi_array:
		if cfi.data == cd:
			remove_target = cfi
			break
			
	if remove_target:
		for i in range(3):
			remove_target.modulate.a = 0
			var tween = create_tween()
			tween.tween_property(remove_target, "modulate:a", 1, GameSetting.aBeat)	
			await tween.finished
			
		cfi_array.erase(remove_target)
		
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
		EventBus.fly_to.emit(remove_target,"customer", GameSetting.aBeat)
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	await _align_cfi()
	await get_tree().create_timer(GameSetting.aBeat*4).timeout
	if cfi_array.size()>= 1:
		cfi_array[0].show_color()
	
	_running__on_customer_approaching = false
	
			
func _align_cfi(imdiate=false):
	var pos = $forcast/start.global_position
	
	for cfi in cfi_array:
		var tween = create_tween()
		var dur = GameSetting.aBeat
		if imdiate:
			dur = 0 
		tween.tween_property(cfi, "global_position", pos, dur)	
		pos += Vector2(75,0)
	
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	
func _on_cash_update(delta):
	var tween = create_tween()
	tween.tween_property(self, "indicated_cash", GameState.run.cash, GameSetting.aBeat)
	#_upd()
	#
#func _on_customer_incoming(cd:CustomerData):
	#_upd()
	#
func _on_stage_ui_setup():
	initialize()
	
func _on_start_fever():
	$fever_ve.visible = true
	$fever_ve/a.visible = true
	$fever_ve/b.visible = false
	for i in range(6):
		$fever_ve/a.visible = not $fever_ve/a.visible
		$fever_ve/b.visible = not $fever_ve/b.visible
		
		await get_tree().create_timer(GameSetting.aBeat*1).timeout
	$omakase.visible = true
	$fever_ve/a.visible = false
	$fever_ve/b.visible = false
	
	await get_tree().create_timer(GameSetting.aBeat*1).timeout
	for cfi in cfi_array:
		cfi.apply_fever()
	loop_fever_cat()

		
var loop_cat = false
func loop_fever_cat():
	if loop_cat:
		return
	loop_cat = true
	while GameState.stage.is_fever():
		$review/neko1.visible = true
		$review/neko2.visible = false
		await get_tree().create_timer(GameSetting.aBeat).timeout
		$review/neko2.visible = true
		$review/neko1.visible = false
		await get_tree().create_timer(GameSetting.aBeat).timeout
