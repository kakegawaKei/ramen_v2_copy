extends Card
class_name CustomerCard

var data:CustomerData

func _ready():
	type = Type.CUSTOMER
	
	
func set_data(data:CustomerData):
	self.data = data
	

	for c in data.colors:
		if c != "white":
			find_child(c).visible = true
	
	$Label.text = str(data.target_score)
				
