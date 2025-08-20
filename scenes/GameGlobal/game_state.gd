extends Node

var rng :RandomNumberGenerator
var  current_customer:Customer
var current_ramen:Ramen

var stage:Stage

func _ready() -> void:
	init_rnd(0)
	
	
func init_rnd(seed):
	rng = RandomNumberGenerator.new()
	rng.seed = seed

func new_customer(cd:Customer):
	current_customer = cd
	
func new_ramen(r:Ramen):
	current_ramen = r

func cleanup_customer():
	current_customer.free()
	current_customer = null
	
func cleanup_ramen():
	current_ramen.free()
	current_ramen = null

func set_stage(s):
	stage = s

func SelectedCards()->CardPlace:
	return $/root/Main/kitchen/CardPlace
