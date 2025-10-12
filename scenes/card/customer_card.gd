extends Card
class_name CustomerCard

var data:CustomerData

func _ready():
	type = Type.CUSTOMER
	
	
func set_data(data:CustomerData):
	self.data = data
	

	$ColorIcon.colors = data.colors
	$score/Label.text = str(data.target_score)
	$tip.text = $tip.text.replace("{val}",str(data.tip))
				
	$crown.visible = data.is_boss
