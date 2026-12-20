extends Node3D
class_name CreepUnit

const Art = preload("res://scripts/world/procedural_art.gd")

var team_id := 0
var ranged := false
var health := 190.0
var move_speed := 3.0
var attack_damage := 18.0
var attack_timer := 0.0
var path_points: Array = []
var path_index := 1
var visual_root: Node3D

func _ready() -> void:
	add_to_group("creeps_%d" % team_id)
	visual_root = Art.create_creep_visual(team_id, ranged)
	add_child(visual_root)

func configure_path(path: Array, offset: float) -> void:
	path_points = path.duplicate()
	if team_id == 1:
		path_points.reverse()
	path_index = 1
	if path_points.size() > 0:
		global_position = path_points[0] + Vector3(0.0, 0.12, offset)

func _process(delta: float) -> void:
	if health <= 0.0:
		queue_free()
		return
	attack_timer = maxf(attack_timer - delta, 0.0)
	var target := _find_enemy_creep(3.0)
	if target != null:
		if attack_timer <= 0.0:
			attack_timer = 1.15
			target.receive_damage(attack_damage)
		return
	if path_index >= path_points.size():
		queue_free()
		return
	var destination: Vector3 = path_points[path_index]
	destination.y = global_position.y
	var direction := destination - global_position
	if direction.length() < 0.85:
		path_index += 1
		return
	global_position = global_position.move_toward(destination, move_speed * delta)
	if direction.length_squared() > 0.01:
		look_at(global_position + direction, Vector3.UP)

func _find_enemy_creep(radius: float) -> Node3D:
	var nearest: Node3D
	var best := radius
	for candidate in get_tree().get_nodes_in_group("creeps_%d" % (1 - team_id)):
		if not is_instance_valid(candidate):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < best:
			best = distance
			nearest = candidate
	return nearest

func receive_damage(amount: float) -> void:
	health = maxf(health - amount, 0.0)
