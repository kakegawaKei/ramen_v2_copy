class_name PackLoader
extends RefCounted

var pack_data = {}

func init():
	

# ファイルオブジェクト作成
	var csv = FileAccess.open("res://data/ramen/pack.txt", FileAccess.READ)
	var line = csv.get_csv_line()
	line = csv.get_csv_line() # 1行目はヘッダーなので読み飛ばす

	# CSVを1行ずつ読み込む
	while line.size() >= 3:
		var pack_id = line[0]
		var topping_id = line[1]
		var num = int(line[2])
		
		if pack_id not in pack_data:
			pack_data[pack_id] = {"pack_table":{}}
		pack_data[pack_id]["pack_table"][topping_id] = num
		
		line = csv.get_csv_line()

	
func create_topping_pack(pack_id) -> ToppingPack:
	var pack = ToppingPack.new()
	pack.pack_table = pack_data[pack_id]["pack_table"]
	pack.pack_id = pack_id
	pack.pack_name = "pack_"+str(pack_id)
	return pack
