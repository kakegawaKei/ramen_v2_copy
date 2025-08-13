extends Node

var rng :RandomNumberGenerator

func _ready() -> void:
	init_rnd(0)
	
	
func init_rnd(seed):
	rng = RandomNumberGenerator.new()
	rng.seed = seed
