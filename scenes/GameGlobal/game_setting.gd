extends Node

var topping_colors:Array[String] = ["newness", "volume", "taste"]
const aBeat = 60.0/128.0

var wilid_card_effect_ids = ["ef_wild"]

var cheat_all_cards_are_wild = true

var card_width = 160
var card_height = 280

var num_initial_hand = 7

var num_max_topping = 6

var colors = {
	"newness":Color(60/256.0, 202/256.0, 216/256.0),
	"taste":Color(179/256.0, 216/256.0, 60/256.0),
	"volume":Color(245/256.0, 85/256.0, 62/256.0),
	"normal":Color(255/256.0, 168/256.0, 58/256.0)
}
