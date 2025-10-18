class_name SaveLoader
# 使い方:
# var result = load_latest_save("user://saves")
# if result:
#     print("最新:", result.path, " stamp=", result.stamp)
#     print(result.data)

# ---------------------------------------------------------

# 保存フォルダ内の save_*.json を列挙して、最新だけ読み込む
static func load_latest_save(dir_path: String):
	var latest := _find_latest_save_file(dir_path)
	if latest == "":
		push_warning("No save_*.json found in: %s" % dir_path)
		return null 
	var data = _load_json(latest)
	print_debug("save_data_loaded:"+latest)
	return data
	
# save_*.json の中で stamp が最大のファイルを探す
static func _find_latest_save_file(dir_path: String) -> String:
	var latest_stamp := ""
	var latest_path := ""

	for fname in DirAccess.get_files_at(dir_path):
		if not _is_save_json(fname):
			continue
		var stamp := _extract_stamp(fname)
		if stamp == "":
			continue
		# yyyymmddhhmmss など固定桁なら、文字列比較で新旧が判定できる
		if latest_stamp == "" or stamp > latest_stamp:
			latest_stamp = stamp
			latest_path  = _join(dir_path, fname)

	return latest_path

# save_*.json 形式か？
static func _is_save_json(fname: String) -> bool:
	return fname.begins_with("savedata_") and fname.ends_with(".json")

# ファイル名 "save_XXXX.json" から XXXX を取り出し、非数字は除去
static func _extract_stamp(fname: String) -> String:
	var core := fname.substr(5, fname.length() - 5 - 5)  # 先頭"save_"(5) と 末尾".json"(5) を除去
	# 念のため非数字を除去（例：ハイフン区切りのケースでも動く）
	var re := RegEx.new()
	re.compile(r"\D")  # 非数字
	return re.sub(core, "", true)

static func _load_json(full_path: String):
	return JSON.parse_string(FileAccess.get_file_as_string(full_path))

# パスを連結（user:///res:// どちらでも）
static func _join(dir_path: String, fname: String) -> String:
	if dir_path.ends_with("/") or dir_path.ends_with("\\"):
		return dir_path + fname
	return dir_path + "/" + fname
