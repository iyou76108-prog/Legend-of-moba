extends Node3D
class_name MobaWorld

const Art = preload("res://scripts/world/procedural_art.gd")
const TowerScript = preload("res://scripts/actors/tower.gd")
const CreepScript = preload("res://scripts/actors/creep.gd")

var lane_paths: Array = []

func build_world() -> void:
	_build_ground()
	_build_lanes_and_river()
	_build_forest()
	_build_bases()
	_build_towers()

func _build_ground() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(164.0, 164.0)
	plane.subdivide_width = 72
	plane.subdivide_depth = 72
	ground.mesh = plane
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.20, 0.34, 0.23)
	material.roughness = 1.0
	ground.material_override = material
	ground.position.y = -0.14
	add_child(ground)

	var outer_ring := MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.top_radius = 82.0
	ring.bottom_radius = 84.0
	ring.height = 0.35
	ring.radial_segments = 64
	outer_ring.mesh = ring
	outer_ring.position.y = -0.38
	outer_ring.material_override = _solid_material(Color(0.11, 0.17, 0.15))
	add_child(outer_ring)

func _build_lanes_and_river() -> void:
	lane_paths = [
		[Vector3(-66, 0, -34), Vector3(-38, 0, -39), Vector3(-8, 0, -27), Vector3(24, 0, -8), Vector3(39, 0, 26), Vector3(66, 0, 34)],
		[Vector3(-58, 0, -58), Vector3(-30, 0, -30), Vector3(0, 0, 0), Vector3(30, 0, 30), Vector3(58, 0, 58)],
		[Vector3(-34, 0, -66), Vector3(-25, 0, -38), Vector3(-8, 0, -8), Vector3(10, 0, 24), Vector3(34, 0, 66)]
	]
	for lane in lane_paths:
		_add_ribbon(lane, 10.0, 0.03, _solid_material(Color(0.43, 0.39, 0.31)))
		_add_ribbon(lane, 7.8, 0.055, _solid_material(Color(0.53, 0.49, 0.40)))

	var river := [
		Vector3(-64, 0, 38), Vector3(-36, 0, 22), Vector3(-12, 0, 8),
		Vector3(12, 0, -8), Vector3(38, 0, -23), Vector3(64, 0, -40)
	]
	var water_material := StandardMaterial3D.new()
	water_material.albedo_color = Color(0.12, 0.38, 0.49, 0.88)
	water_material.roughness = 0.18
	water_material.metallic = 0.08
	water_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_ribbon(river, 12.5, 0.01, water_material)
	for i in range(river.size()):
		var stone := MeshInstance3D.new()
		var stone_mesh := SphereMesh.new()
		stone_mesh.radial_segments = 8
		stone_mesh.rings = 4
		stone.mesh = stone_mesh
		stone.scale = Vector3(1.2, 0.22, 0.8)
		stone.position = river[i] + Vector3(0.0, 0.16, 0.0)
		stone.material_override = _solid_material(Color(0.42, 0.48, 0.45))
		add_child(stone)

func _add_ribbon(points: Array, width: float, height: float, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(points.size() - 1):
		var start: Vector3 = points[i]
		var finish: Vector3 = points[i + 1]
		var direction := (finish - start).normalized()
		var side := Vector3(-direction.z, 0.0, direction.x) * width * 0.5
		var a := start + side + Vector3.UP * height
		var b := start - side + Vector3.UP * height
		var c := finish - side + Vector3.UP * height
		var d := finish + side + Vector3.UP * height
		for vertex in [a, b, c, a, c, d]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = surface.commit()
	mesh_instance.material_override = material
	add_child(mesh_instance)

func _build_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4812048
	var positions: Array[Vector3] = []
	var attempts := 0
	while positions.size() < 92 and attempts < 1200:
		attempts += 1
		var candidate := Vector3(rng.randf_range(-74.0, 74.0), 0.0, rng.randf_range(-74.0, 74.0))
		if _near_lane(candidate, 10.0) or candidate.distance_to(Vector3(-58, 0, -58)) < 14.0 or candidate.distance_to(Vector3(58, 0, 58)) < 14.0:
			continue
		positions.append(candidate)

	var trunks := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = Art.create_tree_trunk_mesh()
	trunks.instance_count = positions.size()
	var crowns := MultiMesh.new()
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	crowns.mesh = Art.create_tree_crown_mesh()
	crowns.instance_count = positions.size()
	for i in range(positions.size()):
		var p := positions[i]
		var scale_value := rng.randf_range(0.78, 1.24)
		trunks.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(scale_value, scale_value, scale_value)), p + Vector3(0.0, 1.1, 0.0)))
		crowns.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(scale_value, scale_value, scale_value)), p + Vector3(0.0, 3.35, 0.0)))
	var trunk_instance := MultiMeshInstance3D.new()
	trunk_instance.multimesh = trunks
	trunk_instance.material_override = _solid_material(Color(0.27, 0.20, 0.14))
	add_child(trunk_instance)
	var crown_instance := MultiMeshInstance3D.new()
	crown_instance.multimesh = crowns
	crown_instance.material_override = _solid_material(Color(0.13, 0.30, 0.19))
	add_child(crown_instance)

func _near_lane(point: Vector3, threshold: float) -> bool:
	for lane in lane_paths:
		for i in range(lane.size() - 1):
			var a: Vector3 = lane[i]
			var b: Vector3 = lane[i + 1]
			var ab := b - a
			var t := clampf((point - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
			if point.distance_to(a + ab * t) < threshold:
				return true
	return false

func _build_bases() -> void:
	for team in [0, 1]:
		var base := Node3D.new()
		base.name = "RadiantCore" if team == 0 else "DireCore"
		base.add_child(Art.create_base_visual(team))
		base.position = Vector3(-58.0, 0.0, -58.0) if team == 0 else Vector3(58.0, 0.0, 58.0)
		add_child(base)

func _build_towers() -> void:
	for lane in lane_paths:
		for team in [0, 1]:
			for progress_value in [0.30, 0.43]:
				var progress: float = float(progress_value)
				var t: float = progress if team == 0 else 1.0 - progress
				var segment_float: float = t * float(lane.size() - 1)
				var segment: int = mini(int(segment_float), lane.size() - 2)
				var blend: float = segment_float - float(segment)
				var position: Vector3 = lane[segment].lerp(lane[segment + 1], blend)
				var tower := TowerScript.new()
				tower.team_id = team
				add_child(tower)
				tower.global_position = position

func spawn_creep(team_id: int, lane_index: int, offset: float = 0.0, ranged: bool = false) -> void:
	if lane_index < 0 or lane_index >= lane_paths.size():
		return
	var creep := CreepScript.new()
	creep.team_id = team_id
	creep.ranged = ranged
	add_child(creep)
	creep.configure_path(lane_paths[lane_index], offset)

func _solid_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material
