extends CharacterBody3D
class_name HeroController

const Art = preload("res://scripts/world/procedural_art.gd")

var team_id := 0
var hero_id := 0
var move_input := Vector2.ZERO
var move_speed := 8.2
var max_health := 760.0
var health := 760.0
var gold := 600
var attack_damage := 48.0
var attack_timer := 0.0
var ability_cooldowns: Array[float] = [0.0, 0.0, 0.0, 0.0]
var visual_root: Node3D

func _ready() -> void:
	name = "PlayerHero"
	add_to_group("heroes_%d" % team_id)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.46
	capsule.height = 2.15
	collision.shape = capsule
	collision.position.y = 1.05
	add_child(collision)
	visual_root = Art.create_hero_visual(team_id, hero_id)
	add_child(visual_root)

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_SPACE:
			request_attack()
		KEY_Q:
			cast_ability(0)
		KEY_W:
			cast_ability(1)
		KEY_E:
			cast_ability(2)
		KEY_R:
			cast_ability(3)

func _physics_process(delta: float) -> void:
	attack_timer = maxf(attack_timer - delta, 0.0)
	for i in range(ability_cooldowns.size()):
		ability_cooldowns[i] = maxf(ability_cooldowns[i] - delta, 0.0)

	var keyboard := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		keyboard.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		keyboard.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		keyboard.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		keyboard.y += 1.0
	var input_vector := move_input if move_input.length() > 0.08 else keyboard
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()
	var direction := Vector3(input_vector.x, 0.0, input_vector.y)
	velocity = direction * move_speed
	velocity.y = 0.0
	move_and_slide()
	if direction.length_squared() > 0.01:
		look_at(global_position + direction, Vector3.UP)
	if is_instance_valid(visual_root):
		visual_root.position.y = 0.035 + sin(Time.get_ticks_msec() * 0.003) * 0.025

func set_move_input(value: Vector2) -> void:
	move_input = value

func request_attack() -> void:
	if attack_timer > 0.0:
		return
	attack_timer = 0.72
	_damage_nearest_target(4.5, attack_damage)

func cast_ability(slot: int) -> void:
	if slot < 0 or slot >= ability_cooldowns.size() or ability_cooldowns[slot] > 0.0:
		return
	var cooldowns := [7.0, 10.0, 14.0, 42.0]
	var radii := [4.5, 6.0, 7.5, 11.0]
	var damages := [78.0, 104.0, 142.0, 290.0]
	ability_cooldowns[slot] = cooldowns[slot]
	_damage_all_targets(radii[slot], damages[slot])
	if is_instance_valid(visual_root):
		visual_root.scale = Vector3.ONE * 1.12
		var tween := create_tween()
		tween.tween_property(visual_root, "scale", Vector3.ONE, 0.28)

func _damage_nearest_target(radius: float, damage: float) -> void:
	var target := _find_nearest_target(radius)
	if target == null:
		return
	var before := float(target.get("health"))
	if target.has_method("receive_damage"):
		target.call("receive_damage", damage)
	if before > 0.0 and float(target.get("health")) <= 0.0:
		gold += 35

func _damage_all_targets(radius: float, damage: float) -> void:
	for group_name in ["creeps_1", "towers_1"]:
		for target in get_tree().get_nodes_in_group(group_name):
			if not is_instance_valid(target):
				continue
			if global_position.distance_to(target.global_position) <= radius:
				if target.has_method("receive_damage"):
					var before := float(target.get("health"))
					target.call("receive_damage", damage)
					if before > 0.0 and float(target.get("health")) <= 0.0 and group_name == "creeps_1":
						gold += 35

func _find_nearest_target(radius: float) -> Node3D:
	var nearest: Node3D
	var best_distance := radius
	for group_name in ["creeps_1", "towers_1"]:
		for candidate in get_tree().get_nodes_in_group(group_name):
			if not is_instance_valid(candidate):
				continue
			var candidate_3d := candidate as Node3D
			if candidate_3d == null:
				continue
			var distance := global_position.distance_to(candidate_3d.global_position)
			if distance < best_distance:
				best_distance = distance
				nearest = candidate_3d
	return nearest

func receive_damage(amount: float) -> void:
	health = maxf(health - amount, 0.0)
	if health <= 0.0:
		health = max_health
		global_position = Vector3(-55.0, 0.15, -55.0)
