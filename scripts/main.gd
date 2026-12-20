extends Node3D

const WorldScript = preload("res://scripts/world/moba_world.gd")
const HeroScript = preload("res://scripts/actors/hero_controller.gd")
const HudScript = preload("res://scripts/ui/mobile_hud.gd")
const WaveScript = preload("res://scripts/systems/wave_spawner.gd")

var world
var hero
var hud
var camera: Camera3D
var wave_spawner

func _ready() -> void:
	_setup_lighting()
	world = WorldScript.new()
	add_child(world)
	world.build_world()

	hero = HeroScript.new()
	hero.team_id = 0
	add_child(hero)
	hero.global_position = Vector3(-55.0, 0.15, -55.0)

	camera = Camera3D.new()
	camera.name = "BattleCamera"
	camera.current = true
	camera.fov = 46.0
	add_child(camera)
	_update_camera(1.0)

	hud = HudScript.new()
	add_child(hud)
	hud.move_changed.connect(hero.set_move_input)
	hud.ability_pressed.connect(hero.cast_ability)
	hud.attack_pressed.connect(hero.request_attack)

	wave_spawner = WaveScript.new()
	add_child(wave_spawner)
	wave_spawner.world = world
	wave_spawner.start_waves()

func _process(delta: float) -> void:
	_update_camera(delta)
	if is_instance_valid(hud) and is_instance_valid(hero):
		hud.update_stats(hero.health, hero.max_health, hero.gold)

func _update_camera(delta: float) -> void:
	if not is_instance_valid(hero) or not is_instance_valid(camera):
		return
	var desired: Vector3 = hero.global_position + Vector3(0.0, 39.0, 34.0)
	camera.global_position = camera.global_position.lerp(desired, min(delta * 4.5, 1.0))
	camera.look_at(hero.global_position + Vector3(0.0, 0.8, 0.0), Vector3.UP)

func _setup_lighting() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.035, 0.055, 0.07)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.79, 0.86)
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-53.0, -32.0, 0.0)
	sun.light_energy = 1.45
	sun.shadow_enabled = true
	add_child(sun)
