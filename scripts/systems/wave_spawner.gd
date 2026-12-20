extends Node
class_name WaveSpawner

var world: Node
var wave_timer := 3.0
var wave_number := 0
var wave_interval := 22.0

func start_waves() -> void:
	wave_timer = 3.0

func _process(delta: float) -> void:
	if not is_instance_valid(world):
		return
	wave_timer -= delta
	if wave_timer <= 0.0:
		wave_number += 1
		_spawn_wave()
		wave_timer = wave_interval

func _spawn_wave() -> void:
	for team in [0, 1]:
		for lane in range(3):
			for i in range(3):
				world.spawn_creep(team, lane, float(i) * 1.9, false)
			world.spawn_creep(team, lane, 6.0, true)
