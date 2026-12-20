# res://autoload/GameManager.gd
extends Node

signal state_changed(new_state: int)
signal match_ended(winner_team: int)

enum State { MENU, PLAYING, VICTORY, DEFEAT }

var state: State = State.MENU
var local_team: int = 0
var enemy_units_alive: int = 0
var player_units_alive: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func start_match() -> void:
	state = State.PLAYING
	state_changed.emit(state)
	await get_tree().process_frame
	_count_units()

func _count_units() -> void:
	player_units_alive = 0
	enemy_units_alive = 0
	for u in get_tree().get_nodes_in_group("units"):
		if u.team == local_team:
			player_units_alive += 1
		else:
			enemy_units_alive += 1
	print("[GameManager] Joueur: %d | Ennemi: %d" % [player_units_alive, enemy_units_alive])

func notify_unit_died(unit: Node) -> void:
	if unit.team == local_team:
		player_units_alive = maxi(0, player_units_alive - 1)
	else:
		enemy_units_alive = maxi(0, enemy_units_alive - 1)
	_check_victory()

func _check_victory() -> void:
	if state != State.PLAYING:
		return
	if enemy_units_alive <= 0 and player_units_alive > 0:
		state = State.VICTORY
		state_changed.emit(state)
		match_ended.emit(local_team)
		print("[GameManager] VICTOIRE")
	elif player_units_alive <= 0:
		state = State.DEFEAT
		state_changed.emit(state)
		match_ended.emit(1 - local_team)
		print("[GameManager] DEFAITE")
