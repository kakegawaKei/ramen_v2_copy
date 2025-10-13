extends Node2D

var text:
	set(x):
		$RichTextLabel.text = x
	get():
		return $RichTextLabel.text

func _ready():
	visible = false
