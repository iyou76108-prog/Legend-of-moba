extends Node3D
class_name MobaProjectile

var target: Node3D
var damage := 35.0
var speed := 18.0
var team_id := 0

func _ready() -> void:
	var orb := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.19
	mesh.height = 0.38
	mesh.radial_segments = 8
	mesh.rings = 5
	orb.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.45, 0.78, 1.0) if team_id == 0 else Color(1.0, 0.42, 0.25)
	material.emission_enabled = true
	material.emission = material.albedo_color
	material.emission_energy_multiplier = 1.6
	orb.material_override = material
	add_child(orb)

func configure(target_node: Node3D, damage_value: float, source_team: int) -> void:
	target = target_node
	damage = damage_value
	team_id = source_team

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	var destination := target.global_position + Vector3(0.0, 0.9, 0.0)
	global_position = global_position.move_toward(destination, speed * delta)
	if global_position.distance_to(destination) < 0.55:
		if target.has_method("receive_damage"):
			target.receive_damage(damage)
		queue_free()
