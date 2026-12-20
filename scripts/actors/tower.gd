extends Node3D
class_name MobaTower

const Art = preload("res://scripts/world/procedural_art.gd")
const ProjectileScript = preload("res://scripts/actors/projectile.gd")

var team_id := 0
var health := 1450.0
var attack_range := 17.0
var attack_damage := 42.0
var attack_period := 1.45
var attack_timer := 0.7

func _ready() -> void:
	add_to_group("towers_%d" % team_id)
	add_child(Art.create_tower_visual(team_id))

func _process(delta: float) -> void:
	if health <= 0.0:
		queue_free()
		return
	attack_timer -= delta
	if attack_timer > 0.0:
		return
	var target := _find_target()
	if target == null:
		return
	attack_timer = attack_period
	var projectile := ProjectileScript.new()
	projectile.configure(target, attack_damage, team_id)
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position + Vector3(0.0, 3.2, 0.0)

func _find_target() -> Node3D:
	var nearest: Node3D
	var best := attack_range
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
