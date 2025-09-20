extends SellingItem
class_name Skill

var activate_timing
var deactivate_timing
var count_down_timing
var count_up = false

var skill_name
var desc

var _cds
var count_donw_steps:
	get():
		return int(_cds)
	set(v):
		if v is int or v is float:
			_cds = v
		else:
			v = v as String
			if v.match("calc=*-lv"):
				var x = v.split("=")[1]
				x = x.split("-")[0]
				_cds = int(x)
				
			else:
				push_error("invalid_count_donw_steps ",v)
				_cds = 0
var count_down_timer

var is_halt = false
var halt_reboot_timing
var halt_timing

#var effect_params = {}
var skill_id
var condition_id
var n:int
var m:int
var x:int = 1
var a:int = 0
var lv:int = 1
var effect_id

var halt_condition_id
var halt_m

enum Mode {BUY, ACTION}
var _mode
var mode:
	set(m):
		_mode = m
		match _mode:
			Mode.ACTION:
				if count_donw_steps == 0:
					$CountDown.visible = false
				else:
					$CountDown.visible = true
					$CountDown.text = str(count_down_timer)
				$activated.visible = false
				lock_for_drag = true
			Mode.BUY:
				$CountDown.visible = false
				lock_for_drag = false
	get():
		return _mode
		
func _ready():
	init()
	super._ready()
	
func init(m = Mode.ACTION):
	count_down_timer = count_donw_steps
	
	mode = m
		
func trigger(timing, trigger_card:ToppingCard):
	
	if timing == halt_reboot_timing:
		skill_halt(false)
		
	if timing == halt_timing and _check_condition(trigger_card, halt_m):
		skill_halt(true)
		
	if timing != count_down_timing and timing != activate_timing:
		return
	if not _check_condition(trigger_card,m):
		return
	
	if timing == count_down_timing:
		count_down()
		
	if timing == activate_timing:
		if count_down_timer == 0 or count_donw_steps == 0:
			skill_activate(trigger_card)
			count_down_timer = count_donw_steps
			$CountDown.text = str(count_down_timer)
	

func skill_activate(trigger_card:ToppingCard):
	if is_halt:
		return
	$activated.visible = true
	await get_tree().create_timer(GameSetting.aBeat/4).timeout
	$activated.visible = false
	match effect_id:
		"give_score_bonus_to_card":
			trigger_card.add_score_bonus(x*lv+a)
		#"give_score_mult_to_card":
			#trigger_card.add_score_mult(x*lv/100.0)
		"give_score_mult_to_ramen":
			GameState.current_ramen.add_score_mult(self, (x*lv+a)/100.0)
		"get_cash":
			GameState.run.add_cash(x*lv+a)
		"draw_card":
			InteractionController.drawcard(InteractionController.DrawTiming.SKILL)	
		"add_hand_limit":
			GameState.stage.add_hand_limit(lv*x+a)
		"give_score_mult_to_card":
			trigger_card.mult_score_mult(x*lv+a)
			
		"unique_give_score_from_trashed_card":
			var a = ceil(trigger_card.get_score() / 2)
			var random_card = GameState.hands().random_choice().add_score_bonus(a)
			
		"unique_no_trash_card_score_boosting":
			trigger_card.add_score_bonus(count_down_timer * lv*x)
			
			

func skill_halt(v):
	is_halt = v
	count_down_timer = 0
	if is_halt:
		if GameState.current_ramen:
			GameState.current_ramen.remove_score_mult(self)

func get_lv_x_a():
	return lv * x+a

func _check_condition(card:ToppingCard,given_m):
	print("_check_condition")
	match condition_id:
		"play_m_or_less":
			return GameState.play_area().num_topping() <= given_m
		"play_m_or_over":
			return GameState.play_area().num_topping() >= given_m
		"is_fever":
			return GameState.stage.is_fever()
		"card_rarity_m_or_less":
			return card.rarity <= given_m
		"card_rarity_m_or_over":
			return card.rarity >= given_m
		"card_rarity_equal_to_m":
			return card.rarity == given_m
	return true

func count_down():
	if is_halt:
		return
		
	if count_up:
		count_down_timer += 1
	else:
		count_down_timer -= 1
		
	
	$CountDown.text = str(count_down_timer)
	
func overlay_show():
	var desc_f =  tr(desc) as String
	desc_f = desc_f.replace("{lv*x+a}", str(get_lv_x_a()))
	desc_f = desc_f.replace("{m}", str(m))
	desc_f = desc_f.replace("{count_donw_steps}", str(count_donw_steps))
	desc_f = desc_f.replace("{counter}", str(count_down_timer))
	desc_f = desc_f.replace("{count_donw_steps}", str(count_donw_steps))
	desc_f = desc_f.replace("{m}", str(m))
	
	$overlay.text = desc_f
func overlay_hide():
	$overlay.text = ""
