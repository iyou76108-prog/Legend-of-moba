extends RefCounted

const KAYKIT_CHARACTER_ROOT := "res://assets/third_party/kaykit-adventurers/addons/kaykit_character_pack_adventures/Characters/gltf/"
const KAYKIT_MODELS := ["Knight.glb", "Barbarian.glb", "Mage.glb", "Rogue.glb", "Rogue_Hooded.glb"]

static func _material(color: Color, metallic: float = 0.0, roughness: float = 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material

static func _sphere(parent: Node3D, position: Vector3, scale_value: Vector3, color: Color, segments: int = 12) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radial_segments = segments
	mesh.rings = 8
	mesh_instance.mesh = mesh
	mesh_instance.position = position
	mesh_instance.scale = scale_value
	mesh_instance.material_override = _material(color, 0.12)
	parent.add_child(mesh_instance)
	return mesh_instance

static func _capsule(parent: Node3D, position: Vector3, radius: float, height: float, color: Color, rotation_value: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 4
	mesh_instance.mesh = mesh
	mesh_instance.position = position
	mesh_instance.rotation = rotation_value
	mesh_instance.material_override = _material(color, 0.18)
	parent.add_child(mesh_instance)
	return mesh_instance

static func create_hero_visual(team_id: int, hero_id: int) -> Node3D:
	var model_index: int = posmod(hero_id, KAYKIT_MODELS.size())
	var character_path: String = KAYKIT_CHARACTER_ROOT + KAYKIT_MODELS[model_index]
	if ResourceLoader.exists(character_path):
		var character_scene := load(character_path) as PackedScene
		if character_scene != null:
			var model := character_scene.instantiate()
			var wrapper := Node3D.new()
			wrapper.name = "HeroVisual_%02d" % hero_id
			wrapper.add_child(model)
			wrapper.scale = Vector3.ONE * 1.35
			_play_idle(model)
			_add_team_marker(wrapper, team_id)
			print("Loaded licensed GLB hero model: ", KAYKIT_MODELS[model_index])
			return wrapper
	push_warning("Licensed KayKit GLB not found. Using temporary fallback art for hero %d." % hero_id)
	return _create_procedural_hero_visual(team_id, hero_id)

static func _play_idle(root: Node) -> void:
	var players := root.find_children("*", "AnimationPlayer", true, false)
	for candidate in players:
		var player := candidate as AnimationPlayer
		if player == null:
			continue
		for animation_name in player.get_animation_list():
			if String(animation_name).to_lower().contains("idle"):
				player.play(animation_name)
				return

static func _add_team_marker(parent: Node3D, team_id: int) -> void:
	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.72
	mesh.bottom_radius = 0.72
	mesh.height = 0.035
	mesh.radial_segments = 28
	marker.mesh = mesh
	marker.position.y = 0.04
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.20, 0.58, 0.94, 0.55) if team_id == 0 else Color(0.90, 0.24, 0.18, 0.55)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.material_override = material
	parent.add_child(marker)

static func _create_procedural_hero_visual(team_id: int, hero_id: int) -> Node3D:
	var root := Node3D.new()
	var team_color := Color(0.20, 0.58, 0.94) if team_id == 0 else Color(0.88, 0.25, 0.20)
	var armor := Color(0.16, 0.22, 0.29) if hero_id % 3 != 1 else Color(0.22, 0.17, 0.34)
	var trim := Color(0.95, 0.72, 0.31)
	_capsule(root, Vector3(0.0, 0.66, 0.0), 0.17, 0.95, armor)
	_sphere(root, Vector3(0.0, 1.29, 0.0), Vector3(0.43, 0.56, 0.30), armor)
	_sphere(root, Vector3(0.0, 1.99, 0.0), Vector3(0.27, 0.31, 0.25), Color(0.78, 0.62, 0.48))
	_sphere(root, Vector3(0.0, 1.37, -0.02), Vector3(0.47, 0.13, 0.32), team_color)
	_sphere(root, Vector3(-0.49, 1.47, 0.0), Vector3(0.23, 0.23, 0.25), trim)
	_sphere(root, Vector3(0.49, 1.47, 0.0), Vector3(0.23, 0.23, 0.25), trim)
	_capsule(root, Vector3(-0.52, 1.11, 0.0), 0.13, 0.78, armor, Vector3(0.0, 0.0, -0.28))
	_capsule(root, Vector3(0.52, 1.11, 0.0), 0.13, 0.78, armor, Vector3(0.0, 0.0, 0.28))
	_capsule(root, Vector3(-0.22, 0.27, 0.0), 0.15, 0.62, Color(0.13, 0.16, 0.20))
	_capsule(root, Vector3(0.22, 0.27, 0.0), 0.15, 0.62, Color(0.13, 0.16, 0.20))
	var crest := MeshInstance3D.new()
	var crest_mesh := CylinderMesh.new()
	crest_mesh.top_radius = 0.025
	crest_mesh.bottom_radius = 0.24
	crest_mesh.height = 0.48
	crest_mesh.radial_segments = 7
	crest.mesh = crest_mesh
	crest.position = Vector3(0.0, 2.26, 0.0)
	crest.material_override = _material(team_color, 0.3)
	root.add_child(crest)
	_sphere(root, Vector3(0.0, 2.02, -0.235), Vector3(0.065, 0.045, 0.035), Color(0.95, 0.88, 0.55), 8)
	return root

static func create_creep_visual(team_id: int, ranged: bool = false) -> Node3D:
	var root := Node3D.new()
	var faction := Color(0.24, 0.57, 0.88) if team_id == 0 else Color(0.83, 0.25, 0.22)
	var body_color := Color(0.30, 0.34, 0.38) if not ranged else Color(0.39, 0.31, 0.22)
	_capsule(root, Vector3(0.0, 0.43, 0.0), 0.16, 0.55, body_color)
	_sphere(root, Vector3(0.0, 0.88, 0.0), Vector3(0.25, 0.28, 0.23), body_color)
	_sphere(root, Vector3(0.0, 0.62, -0.02), Vector3(0.28, 0.08, 0.24), faction)
	_capsule(root, Vector3(-0.25, 0.47, 0.0), 0.09, 0.44, body_color, Vector3(0.0, 0.0, -0.48))
	_capsule(root, Vector3(0.25, 0.47, 0.0), 0.09, 0.44, body_color, Vector3(0.0, 0.0, 0.48))
	if ranged:
		_sphere(root, Vector3(0.0, 1.18, 0.0), Vector3(0.12, 0.12, 0.12), Color(0.92, 0.70, 0.27))
	return root

static func create_tower_visual(team_id: int) -> Node3D:
	var root := Node3D.new()
	var faction := Color(0.20, 0.52, 0.90) if team_id == 0 else Color(0.82, 0.22, 0.18)
	var stone := Color(0.37, 0.40, 0.43)
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 1.0
	base_mesh.bottom_radius = 1.25
	base_mesh.height = 0.85
	base_mesh.radial_segments = 9
	base.mesh = base_mesh
	base.position.y = 0.43
	base.material_override = _material(stone)
	root.add_child(base)
	var shaft := MeshInstance3D.new()
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.46
	shaft_mesh.bottom_radius = 0.75
	shaft_mesh.height = 2.3
	shaft_mesh.radial_segments = 8
	shaft.mesh = shaft_mesh
	shaft.position.y = 1.95
	shaft.material_override = _material(stone)
	root.add_child(shaft)
	var crown := MeshInstance3D.new()
	var crown_mesh := CylinderMesh.new()
	crown_mesh.top_radius = 0.12
	crown_mesh.bottom_radius = 0.85
	crown_mesh.height = 1.0
	crown_mesh.radial_segments = 8
	crown.mesh = crown_mesh
	crown.position.y = 3.55
	crown.material_override = _material(faction, 0.28)
	root.add_child(crown)
	_sphere(root, Vector3(0.0, 3.45, 0.0), Vector3(0.34, 0.42, 0.34), faction, 10)
	return root

static func create_base_visual(team_id: int) -> Node3D:
	var root := Node3D.new()
	var faction := Color(0.20, 0.52, 0.90) if team_id == 0 else Color(0.82, 0.22, 0.18)
	var platform := MeshInstance3D.new()
	var platform_mesh := CylinderMesh.new()
	platform_mesh.top_radius = 5.2
	platform_mesh.bottom_radius = 6.2
	platform_mesh.height = 1.0
	platform_mesh.radial_segments = 12
	platform.mesh = platform_mesh
	platform.position.y = 0.4
	platform.material_override = _material(Color(0.30, 0.33, 0.36))
	root.add_child(platform)
	_sphere(root, Vector3(0.0, 2.0, 0.0), Vector3(2.15, 2.4, 2.15), faction, 14)
	_sphere(root, Vector3(0.0, 4.0, 0.0), Vector3(0.75, 0.9, 0.75), Color(0.93, 0.78, 0.42), 12)
	return root

static func create_tree_trunk_mesh() -> Mesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.20
	mesh.bottom_radius = 0.33
	mesh.height = 2.6
	mesh.radial_segments = 6
	return mesh

static func create_tree_crown_mesh() -> Mesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 1.25
	mesh.height = 3.2
	mesh.radial_segments = 7
	return mesh
