extends Node

# ターム辞書（必要なら言語ごとに分岐させることも可能）
var term_dict = {
}
var icon_dict = {
	"icon:taste":"[img={width:32, valign:center}]res://assets/my_assets/images/icons/taste.png[/img]",
	"icon:newness":"[img={width:32, valign:center}]res://assets/my_assets/images/icons/newness.png[/img]",
	"icon:volume":"[img={width:32, valign:center}]res://assets/my_assets/images/icons/volume.png[/img]",
	"icon:cash":"[img={width:32, valign:center}]res://assets/my_assets/images/kitchen/cash_icon.png[/img]"
}

func _ready():
	#var locale = TranslationServer.get_locale()
	#var file = FileAccess.open("res://locale/"+locale+".csv", FileAccess.READ)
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
	term_dict = {
		"elapsed_days":	"経過日数",
		"humanity":	"人間性",
		"profit":	"売り上げ",
		"deficit":	"原材料費",
		"cred_level":	"[名店レベル]",
		"location_fee":	"[場所代]",
		"cash":	"所持金",
		"taste":	"{icon:taste}[美味しさ]",
		"volume":	"{icon:volume}[満足感]",
		"newness":	"{icon:newness}[斬新さ]",
		"local_cred":	"[☆評判]",
		"click":	"クリック",
	}

func replace_terms(text: String) -> String:
	var ans = text.format(term_dict)
	ans = ans.format(icon_dict)
	return ans
