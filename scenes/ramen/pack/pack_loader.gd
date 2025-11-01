class_name PackLoader
extends RefCounted

var pack_table = {}
var pack_info

func init():
	

# ファイルオブジェクト作成
	var csv = FileAccess.open("res://data/ramen/pack.csv", FileAccess.READ)
	var line = csv.get_csv_line()
	line = csv.get_csv_line() # 1行目はヘッダーなので読み飛ばす

	# CSVを1行ずつ読み込む
	while line.size() >= 3:
		var pack_id = line[0]
		var topping_id = line[1]
		var num = int(line[2])
		
		if pack_id not in pack_table:
			pack_table[pack_id] = {"pack_table":{}}
		pack_table[pack_id]["pack_table"][topping_id] = num
		
		line = csv.get_csv_line()

	pack_info = JSON.parse_string(FileAccess.get_file_as_string("res://data/ramen/pack_info.json"))
	
func create_topping_pack(pack_id) -> ToppingPack:
	var pack = ToppingPack.new()
	var data = pack_info[pack_id]
	
	pack.pack_id = pack_id
	pack.pack_name = _fetch(data,"pack_nm",str(pack_id))
	pack.pack_desc = _fetch(data,"pack_desc","")
	pack.price = _fetch(data,"price",0)
	pack.colors = _fetch(data,"color",str(pack_id))
	pack.rarity = _fetch(data,"rarity",0)
	
	
	
	for i in [1,2,3]:
		var weight = int(_fetch(data,"weight_"+str(i),0))
		var appear_stage_idx = int(_fetch(data,"appear_stage_idx_"+str(i),0))
		if weight != 0:
			pack.appear_weight_by_stage_idx[appear_stage_idx] = weight
	
	pack.pack_table = pack_table[pack_id]["pack_table"]
	
	return pack

	
func _fetch(data,key, default= null):
	if key in data:
		return data[key]
	return default

func get_pack_catalogue()->Array:
	var res = []
	for pack_id in pack_info:
		res.append(create_topping_pack(pack_id))
	return res
