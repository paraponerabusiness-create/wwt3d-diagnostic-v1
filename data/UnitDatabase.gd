# res://data/UnitDatabase.gd
extends Node

const UNITS := {
	"tank_light": {
		"name": "Char leger",
		"max_hp": 120.0,
		"armor": 8.0,
		"move_speed": 11.0,
		"damage": 18.0,
		"range": 22.0,
		"fire_rate": 1.2,
		"color": Color(0.35, 0.55, 0.30),
	},
	"tank_medium": {
		"name": "Char moyen",
		"max_hp": 200.0,
		"armor": 18.0,
		"move_speed": 8.0,
		"damage": 32.0,
		"range": 28.0,
		"fire_rate": 0.9,
		"color": Color(0.40, 0.42, 0.28),
	},
	"tank_heavy": {
		"name": "Char lourd",
		"max_hp": 320.0,
		"armor": 32.0,
		"move_speed": 5.5,
		"damage": 55.0,
		"range": 32.0,
		"fire_rate": 0.55,
		"color": Color(0.28, 0.30, 0.22),
	},
}

func get_stats(id: String) -> Dictionary:
	return UNITS.get(id, UNITS["tank_medium"]).duplicate()
