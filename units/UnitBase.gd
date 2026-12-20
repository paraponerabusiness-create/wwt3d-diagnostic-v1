# res://units/UnitBase.gd
class_name UnitBase
extends CharacterBody3D

signal died(unit: UnitBase)
signal health_changed(current: float, maximum: float)
signal selected_changed(is_selected: bool)

@export var unit_type: String = "tank_medium"
@export var team: int = 0

var max_hp: float = 200.0
var armor: float = 15.0
var move_speed: float = 8.0
var damage: float = 30.0
var attack_range: float = 28.0
var fire_rate: float = 1.0
var current_hp: float = 200.0

var is_selected: bool = false :
	set(value):
		is_selected = value
		selected_changed.emit(value)
		if selection_ring:
			selection_ring.visible = value

var move_target: Vector3 = Vector3.ZERO
var has_move_order: bool = false
var attack_target: UnitBase = null
var fire_cooldown: float = 0.0
var unit_id_runtime: int = 0
var body_mesh: MeshInstance3D
var selection_ring: MeshInstance3D
var hp_bar: Label3D

func _ready() -> void:
	unit_id_runtime = get_instance_id()
	_apply_stats()
	_build_visual()
	add_to_group("units")
	add_to_group("team_%d" % team)
	current_hp = max_hp
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 1.6, 3.6)
	shape.shape = box
	shape.position.y = 0.8
	add_child(shape)
	collision_layer = 1
	collision_mask = 1 | 2

func _apply_stats() -> void:
	var s: Dictionary = UnitDatabase.get_stats(unit_type)
	max_hp = s.get("max_hp", 200.0)
	armor = s.get("armor", 15.0)
	move_speed = s.get("move_speed", 8.0)
	damage = s.get("damage", 30.0)
	attack_range = s.get("range", 28.0)
	fire_rate = s.get("fire_rate", 1.0)

func _build_visual() -> void:
	var s: Dictionary = UnitDatabase.get_stats(unit_type)
	var col: Color = s.get("color", Color(0.4, 0.42, 0.28))
	body_mesh = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(2.2, 1.2, 3.4)
	body_mesh.mesh = box
	body_mesh.position.y = 0.7
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.75
	body_mesh.material_override = mat
	add_child(body_mesh)
	var turret := MeshInstance3D.new()
	var tbox := BoxMesh.new()
	tbox.size = Vector3(1.4, 0.7, 1.6)
	turret.mesh = tbox
	turret.position = Vector3(0, 1.45, 0.2)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = col.darkened(0.15)
	turret.material_override = tmat
	add_child(turret)
	var barrel := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.15
	cyl.height = 2.2
	barrel.mesh = cyl
	barrel.rotation_degrees.x = 90
	barrel.position = Vector3(0, 1.45, -1.4)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.15, 0.15, 0.12)
	barrel.material_override = bmat
	add_child(barrel)
	selection_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.9
	torus.outer_radius = 2.15
	selection_ring.mesh = torus
	selection_ring.position.y = 0.08
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.2, 0.85, 1.0, 0.75)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	selection_ring.material_override = rmat
	selection_ring.visible = false
	add_child(selection_ring)
	hp_bar = Label3D.new()
	hp_bar.text = "HP"
	hp_bar.font_size = 32
	hp_bar.position = Vector3(0, 2.4, 0)
	hp_bar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	hp_bar.modulate = Color(0.3, 1.0, 0.3)
	add_child(hp_bar)
	_update_hp_bar()

func _physics_process(delta: float) -> void:
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	if has_move_order:
		var dir := move_target - global_position
		dir.y = 0.0
		var dist := dir.length()
		if dist > 0.8:
			dir = dir.normalized()
			velocity = dir * move_speed
			var target_basis := Basis.looking_at(dir, Vector3.UP)
			transform.basis = transform.basis.slerp(target_basis, 6.0 * delta)
			move_and_slide()
		else:
			velocity = Vector3.ZERO
			has_move_order = false
	else:
		velocity = Vector3.ZERO
	if attack_target and is_instance_valid(attack_target):
		var to_t := attack_target.global_position - global_position
		to_t.y = 0.0
		if to_t.length() <= attack_range:
			has_move_order = false
			if fire_cooldown <= 0.0:
				_fire_at(attack_target)
				fire_cooldown = 1.0 / maxf(0.1, fire_rate)
		else:
			move_target = attack_target.global_position
			has_move_order = true
	elif attack_target:
		attack_target = null

func _fire_at(target: UnitBase) -> void:
	if not is_instance_valid(target):
		return
	target.take_damage(damage, self)
	if AudioManager:
		AudioManager.play_weapon_fire("cannon_medium", global_position)

func take_damage(amount: float, _attacker: UnitBase = null) -> void:
	var mitigated := maxf(0.0, amount - armor * 0.35)
	current_hp -= mitigated
	health_changed.emit(current_hp, max_hp)
	_update_hp_bar()
	if current_hp <= 0.0:
		die()

func die() -> void:
	died.emit(self)
	if GameManager:
		GameManager.notify_unit_died(self)
	if AudioManager:
		AudioManager.play_explosion(global_position, "medium")
	queue_free()

func _update_hp_bar() -> void:
	if hp_bar:
		var ratio := current_hp / max_hp
		hp_bar.text = "%d" % int(current_hp)
		hp_bar.modulate = Color(1.0 - ratio, ratio, 0.15)

func order_move(pos: Vector3) -> void:
	move_target = pos
	has_move_order = true
	attack_target = null

func order_attack(target: UnitBase) -> void:
	if target and target.team != team:
		attack_target = target
		has_move_order = false

func set_selected(value: bool) -> void:
	is_selected = value
