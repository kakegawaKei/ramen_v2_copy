extends Area2D
class_name SkillUpdateButton

var skill:Skill
var fee
func on_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed:
		#if is_selectable:
		# クリック情報を作ってEventBus経由で通知
		
		print_debug("released")
		
		if GameState.run.cash < fee:
			print_debug("lack_of_money")
			return
		if GameState.run.skill_id_list[skill.skill_id] >= skill.max_lv:
			return
			
		var local_pos := to_local(event.position)
		EventBus.try_to_buy.emit(self)

func set_skill(s:Skill):
	skill = s
	fee = GameState.run.get_skill_update_fee(skill.skill_id)
	$fee.text = "Update" + "\n" + str(fee)
	
func overlay_show():
	$overlay.text = skill.get_desc(true)
	skill.overlay_show()
	
func overlay_hide():
	$overlay.text = ""
	skill.overlay_hide()

func selling_price():
	return fee
