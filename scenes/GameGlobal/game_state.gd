extends Node

var rng :RandomNumberGenerator
var  current_customer:Customer
var current_ramen:Ramen

var stage:Stage
var run:Run
var deck:Deck
var num_initial_hand = 6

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

func set_run(r):
	run = r
	
func set_deck(d):
	deck = d

func selectedCards()->CardPlace:
	return $/root/Main/kitchen/SelectedCards

func hands()->CardPlace:
	return $/root/Main/kitchen/CardPlace
