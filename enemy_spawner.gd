extends Node
signal wave_finished

@export var enemy_scenes: Array[PackedScene] = [] # Array of enemy scenes
@export var spawn_delay: float = 0.5
@export var spawn_points: Array[NodePath] = []    # Spawn point NodePaths

var active_enemies: Array[Node] = []
var spawning_wave: bool = false


func spawn_wave(wave_data: Array) -> void:
	if spawning_wave:
		push_warning("[EnemySpawner] Tried to start a new wave while one is still active.")
		return

	print("[EnemySpawner] Starting wave of %d enemies." % wave_data.size())
	spawning_wave = true
	await _spawn_wave_sequence(wave_data)


func _spawn_wave_sequence(wave_data: Array) -> void:
	for enemy_type in wave_data:
		_spawn_enemy(enemy_type)
		await get_tree().create_timer(spawn_delay).timeout

	print("[EnemySpawner] Finished spawning enemies, waiting for them to clear...")
	await _wait_until_cleared()

	print("[EnemySpawner] ✅ Wave cleared! Emitting signal.")
	spawning_wave = false
	emit_signal("wave_finished")


func _spawn_enemy(enemy_type: int) -> void:
	if enemy_type < 0 or enemy_type >= enemy_scenes.size():
		push_error("[EnemySpawner] Invalid enemy type %d" % enemy_type)
		return

	var enemy_scene := enemy_scenes[enemy_type]
	var enemy := enemy_scene.instantiate()
	if enemy == null:
		push_warning("[EnemySpawner] Could not instantiate enemy %d" % enemy_type)
		return
	enemy.process_mode = Node.PROCESS_MODE_INHERIT
	# Optional: random spawn point
	if spawn_points.size() > 0:
		var spawner := get_node_or_null(spawn_points[randi() % spawn_points.size()])
		if spawner and spawner is Node2D:
			enemy.global_position = spawner.global_position

	add_child(enemy)
	active_enemies.append(enemy)
	print("[EnemySpawner] Spawned enemy of type %d. Active count: %d" % [enemy_type, active_enemies.size()])

	# Remove enemy from list when it exits or dies
	enemy.connect("tree_exited", Callable(self, "_on_enemy_removed").bind(enemy))
	if enemy.has_signal("died"):
		enemy.connect("died", Callable(self, "_on_enemy_removed").bind(enemy))


func _on_enemy_removed(enemy: Node) -> void:
	if enemy in active_enemies:
		active_enemies.erase(enemy)
		print("[EnemySpawner] Enemy removed. Remaining: %d" % active_enemies.size())


func _wait_until_cleared() -> void:
	var timeout := 20.0
	var start := Time.get_ticks_msec() / 1000.0
	while active_enemies.size() > 0:
		await get_tree().create_timer(0.5).timeout
		active_enemies = active_enemies.filter(func(e): return is_instance_valid(e))
		if Time.get_ticks_msec() / 1000.0 - start > timeout:
			push_warning("[EnemySpawner] ⚠️ Timeout waiting for enemies to clear.")
			active_enemies.clear()
			break
