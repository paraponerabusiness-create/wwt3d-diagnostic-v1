# res://systems/SelectionController.gd
extends Node3D

@onready var camera: Camera3D = $"../Camera3D"

var selected: Array[UnitBase] = []
var local_team: int = 0

# Touch state
var _touch_start_pos: Vector2 = Vector2.ZERO
var _touch_active: bool = false
const TAP_MAX_DIST := 24.0  # pixels – beyond this is a drag (ignored for now)

func _ready() -> void:
	local_team = GameManager.local_team

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.state != GameManager.State.PLAYING:
		return

	# --- Mouse (desktop / emulated) ---
	if event is InputEventMouseButton and event.pressed:
		var mouse_pos: Vector2 = event.position
		var result := _raycast(mouse_pos)
		if event.button_index == MOUSE_BUTTON_LEFT:
			_handle_select(result, event.shift_pressed)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_handle_command(result)
			get_viewport().set_input_as_handled()
		return

	# --- Touch (Safari iPhone / mobile) ---
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_start_pos = event.position
			_touch_active = true
		else:
			# Released – treat as tap if finger did not move much
			if _touch_active and event.position.distance_to(_touch_start_pos) <= TAP_MAX_DIST:
				_handle_touch_tap(event.position)
			_touch_active = false
			get_viewport().set_input_as_handled()

func _handle_touch_tap(screen_pos: Vector2) -> void:
	var result := _raycast(screen_pos)
	if result.is_empty():
		return
	var collider = result.get("collider")
	if collider is UnitBase and collider.team == local_team:
		# Tap friendly unit → select (replace)
		_handle_select(result, false)
	else:
		# Tap ground or enemy → command (move or attack)
		_handle_command(result)

func _raycast(screen_pos: Vector2) -> Dictionary:
	if not camera:
		return {}
	var from := camera.project_ray_origin(screen_pos)
	var to := from + camera.project_ray_normal(screen_pos) * 500.0
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1 | 2
	return space.intersect_ray(query)

func _handle_select(result: Dictionary, add_mode: bool) -> void:
	if not add_mode:
		_clear_selection()
	if result.is_empty():
		return
	var collider = result.get("collider")
	if collider is UnitBase and collider.team == local_team:
		_select_unit(collider)

func _handle_command(result: Dictionary) -> void:
	if selected.is_empty() or result.is_empty():
		return
	var collider = result.get("collider")
	var point: Vector3 = result.get("position", Vector3.ZERO)
	if collider is UnitBase and collider.team != local_team:
		for u in selected:
			if is_instance_valid(u):
				u.order_attack(collider)
	else:
		for u in selected:
			if is_instance_valid(u):
				u.order_move(point)

func _select_unit(unit: UnitBase) -> void:
	if unit in selected:
		return
	selected.append(unit)
	unit.set_selected(true)
	unit.died.connect(_on_unit_died.bind(unit), CONNECT_ONE_SHOT)

func _clear_selection() -> void:
	for u in selected:
		if is_instance_valid(u):
			u.set_selected(false)
	selected.clear()

func _on_unit_died(unit: UnitBase) -> void:
	selected.erase(unit)
