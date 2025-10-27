extends Node

# ターム辞書（必要なら言語ごとに分岐させることも可能）
var term_dict = {
}
var icon_dict = {
	#"{icon:taste}":"[img={width:32, valign:center}]res://assets/my_assets/images/icons/taste.png[/img]",
	#"{icon:newness}":"[img={width:32, valign:center}]res://assets/my_assets/images/icons/newness.png[/img]",
	#"{icon:volume}":"[img={width:32, valign:center}]res://assets/my_assets/images/icons/volume.png[/img]",
	#"{icon:cash}":"[img={width:32, valign:center}]res://assets/my_assets/images/kitchen/cash_icon.png[/img]"
	"icon:heart":"[img={width:48, valign:center}]res://texture/card/icon_heart.tres[/img]",
	"icon:all":"[img={width:48, valign:center}]res://texture/card/icon_color_all.tres[/img]",
}

func _ready():
	tr("test")
	var locale = TranslationServer.get_locale()
	print_debug(locale)
	#var file = FileAccess.open("res://translation//translation.csv", FileAccess.READ)
	#var line = file.get_csv_line()
	#
	#while line.size() >= 2: # 横方向の項目数が足りない場合は終了
		#if line[0].begins_with("{"):
			#var key = line[0]
			#key = key.replace("{","")
			#key = key.replace("}","")
			#term_dict[key] = line[1]
		#line = file.get_csv_line()
	#file.close()

func replace_terms(text: String) -> String:
	var ans = text.format(term_dict)
	ans = ans.format(icon_dict)
	return ans
