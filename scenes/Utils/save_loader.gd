class_name SaveLoader
# 使い方:
# var result = load_latest_save("user://saves")
# if result:
#     print("最新:", result.path, " stamp=", result.stamp)
#     print(result.data)

# ---------------------------------------------------------
static var dir_path := ProjectSettings.globalize_path("user://savedata")
# 保存フォルダ内の save_*.json を列挙して、最新だけ読み込む
	

static func load_latest_save(running_data_only = true):
	var latest := _find_latest_save_file(dir_path)
	if latest == "":
		push_warning("No save_*.json found in: %s" % dir_path)
		return null 
	var save_data_group = _load_json(latest)
	print_debug("save_data_loaded:"+latest)
	
	if running_data_only and save_data_group["metadata"]["run_state"] != "RUNNING":
		return null
	return find_lates_savedata_from_group(save_data_group)
	
static func find_lates_savedata_from_group(save_data_group):
	var max_key = ""
	for key in save_data_group["save_datas"]:
		if key > max_key:
			max_key = key

	return save_data_group["save_datas"][max_key]
	
# save_*.json の中で stamp が最大のファイルを探す
static func _find_latest_save_file(dir_path: String) -> String:
	var latest_stamp := ""
	var latest_path := ""

	for fname in DirAccess.get_files_at(dir_path):
		if not _is_save_json(fname):
			continue
		var stamp := fname
		if latest_stamp == "" or stamp > latest_stamp:
			latest_stamp = stamp
			latest_path  = _join(dir_path, fname)

	return latest_path

# save_*.json 形式か？
static func _is_save_json(fname: String) -> bool:
	return fname.begins_with("savedata_") and fname.ends_with(".json")


static func _load_json(full_path: String):
	return JSON.parse_string(FileAccess.get_file_as_string(full_path))

# パスを連結（user:///res:// どちらでも）
static func _join(dir_path: String, fname: String) -> String:
	if dir_path.ends_with("/") or dir_path.ends_with("\\"):
		return dir_path + fname
	return dir_path + "/" + fname

static func create_save_data_name(data):
	return "savedata_%s.json" % data["data"]["run"]["timestamp_str"]
	
	

static func save():
	# データ整形
	var data = GameState.create_save_data()
	var path = _join(dir_path, create_save_data_name(data))
	
	if not DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_recursive_absolute(dir_path)
	
	var run_state = "RUNNING"
	if GameState.run.is_cleared:
		run_state = "CLEARED"
	elif GameState.run.is_stopped:
		run_state = "STOPPED"
	elif GameState.run.is_game_over:
		run_state = "GAME_OVER"
		
		

	var save_data_group = {}
	if FileAccess.file_exists(path):
		save_data_group = _load_json(path)
		print("find exsitingg save data group")
	else:
		print_debug("no existingg save data group")
		save_data_group["metadata"] = {}
		save_data_group["metadata"]["game_start_timestamp"] = data["data"]["run"]["timestamp_str"]
		save_data_group["save_datas"] = {}
		save_data_group["stage_results"] = {}
		
	save_data_group["save_datas"][Util.get_timestamp_str()] = data
	save_data_group["metadata"]["run_state"] = run_state
	
	if GameState.run.latest_stage_result:
		save_data_group["stage_results"][GameState.run.stage_idx-1] = GameState.run.latest_stage_result
		
	# 書き出し
	var json_text := JSON.stringify(save_data_group, "  ")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Failed to open file for write: %s (err=%d)" % [path, FileAccess.get_open_error()])
		return
	f.store_string(json_text)
	f.close()
	print_debug("Saved:", path)

static func exist_running_savedata()->bool:
	if not load_latest_save():
		return false
	return true
		
	
