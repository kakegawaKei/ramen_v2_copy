extends Card
class_name CustomerCard

var data:CustomerData

func _ready():
	type = Type.CUSTOMER
	
	
func set_data(data:CustomerData):
	self.data = data
	

	$ColorIcon.colors = data.colors
	$Label.text = str(data.target_score)
				
