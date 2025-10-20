extends Node2D
@export var block_overlay = true

func _ready():
	if not block_overlay:
		$OverlayStopper.collision_layer = 0
