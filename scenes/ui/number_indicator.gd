extends Control

var container

static var textures = {}
static var is_loaded = false

static func get_texture(idx):
	if not is_loaded:
		is_loaded = true
		for i in range(10):
			textures[i] = load("res://texture/ui_num/num_"+str(i)+".tres")
			
		textures[-1] = load("res://texture/ui_num/num_m.tres")
		textures["d"] = load("res://texture/ui_num/num_d.tres")
		textures["x"] = load("res://texture/ui_num/num_x.tres")
	return textures[idx]
	
func _ready():
	container = $HB
	reset()
	
func set_number(num, d=0):
	reset()
	
	if num < 0:
		add_texture(get_texture(-1))
		num *= -1
		print("MMM")
	elif num == 0:
		add_texture(get_texture(0))
		return
	
	num = int(num * pow(10,d))	
	var c = 0
	while num > 0:
		if d > 0 and c ==  d:
			add_texture(get_texture("d"))
		var n = num % 10
		add_texture(get_texture(n))
		
		num /= 10
		c += 1

func reset():
	for c in $HB.get_children():
		$HB.remove_child(c)

func add_prefix(c):
	add_texture(get_texture(c))
	

func add_texture(tex: Texture2D, name := "DynamicTexture") -> TextureRect:

	var tr := TextureRect.new()
	tr.name = name
	tr.texture = tex
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE  # クリックを親に通したい場合

	container.add_child(tr)
#
	## 親が「普通の Control」の場合はアンカーを設定（フルサイズで貼る例）
	#if not (container is Container):  # HBox/VBox/Grid などの *Container* ではない時だけ
		#tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	#else:
		## Container 配下ではサイズは Container が決めるので、最小サイズなどで調整
		#tr.custom_minimum_size = Vector2(128, 128)
		#tr.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		#tr.size_flags_vertical   = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER

	return tr
