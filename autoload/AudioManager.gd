# res://autoload/AudioManager.gd
extends Node

var _players: Array[AudioStreamPlayer3D] = []
const MAX_PLAYERS := 12

func play_sfx_3d(_category: String, _sub: String, position: Vector3, volume_db: float = 0.0) -> void:
	pass

func play_weapon_fire(category: String, position: Vector3) -> void:
	play_sfx_3d("weapons", category, position)

func play_explosion(position: Vector3, _size: String = "medium", _secondary: bool = true) -> void:
	play_sfx_3d("destruction", "explosion", position)

func update_engine(_unit_id: int, _position: Vector3, _speed_ratio: float, _vehicle_type: String = "tank") -> void:
	pass

func stop_engine(_unit_id: int) -> void:
	pass

func set_environment(_env: String) -> void:
	pass
