extends Node

# === Inspector ===
@export var wave_files: Array[Resource] = []                    # drop your .tres wave files here
@export var enemy_spawner_path: NodePath = NodePath("EnemySpawner") # path to your spawner (or set in inspector)

# UI (optional) - paths to UI Buttons (set in inspector or leave blank)
@export var start_button_path: NodePath = NodePath("")   # e.g. "CanvasLayer/Start_Button"
@export var pause_button_path: NodePath = NodePath("")   # e.g. "CanvasLayer/Pause_Button"

# Pause options
@export var pause_between_waves_enabled: bool = true
@export var pause_timeout: float = 0.0                # 0 => require manual resume
@export var start_resume_action: String = "ui_accept" # same key to start/resume

# === Runtime state ===
var current_wave_index: int = 0
var running_wave: bool = false
var waiting_to_start: bool = false
var release_2 = false

var enemy_spawner: Node = null
var start_button: Button = null
var pause_button: Button = null


func _ready() -> void:
	print("[SceneHandler] Ready.")
	# Ensure this node still processes while the tree is paused (so it can detect resume input)
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Start paused so player must press to begin
	if get_tree() != null:
		get_tree().paused = true
	print("[SceneHandler] Game starts paused — press '%s' or Start Button to begin." % start_resume_action)

	# find UI buttons if paths provided
	if start_button_path != NodePath(""):
		start_button = get_node_or_null(start_button_path)
		if start_button:
			# connect safely
			if not start_button.is_connected("pressed", Callable(self, "_on_start_button_pressed")):
				start_button.connect("pressed", Callable(self, "_on_start_button_pressed"))
			start_button.visible = true
	if pause_button_path != NodePath(""):
		pause_button = get_node_or_null(pause_button_path)
		if pause_button:
			if not pause_button.is_connected("pressed", Callable(self, "_on_pause_button_pressed")):
				pause_button.connect("pressed", Callable(self, "_on_pause_button_pressed"))
			pause_button.visible = false

	# Defer spawner lookup so scene tree is settled
	call_deferred("_ensure_enemy_spawner")


func _ensure_enemy_spawner() -> void:
	# Try inspector-provided path first
	enemy_spawner = get_node_or_null(enemy_spawner_path)

	# fallback: common sibling/child names and searching current scene
	if enemy_spawner == null:
		enemy_spawner = get_node_or_null("EnemySpawner")
	if enemy_spawner == null:
		enemy_spawner = get_node_or_null("Enemy Spawner")
	if enemy_spawner == null:
		# search current scene recursively for a node that implements spawn_wave
		var cs = get_tree().current_scene
		if cs:
			enemy_spawner = _find_node_with_method(cs, "spawn_wave")
	if enemy_spawner == null:
		# last resort: search whole tree
		enemy_spawner = get_tree().get_root().find_node("EnemySpawner", true, false)

	if enemy_spawner == null:
		push_error("[SceneHandler] EnemySpawner not found (will retry).")
		# retry after a small delay (in case spawner is instanced later)
		await get_tree().create_timer(0.25).timeout
		call_deferred("_ensure_enemy_spawner")
		return

	print("[SceneHandler] ✅ EnemySpawner found:", enemy_spawner.get_path())

	# connect wave_finished signal (safe)
	if enemy_spawner.has_signal("wave_finished"):
		if not enemy_spawner.is_connected("wave_finished", Callable(self, "_on_wave_finished")):
			enemy_spawner.connect("wave_finished", Callable(self, "_on_wave_finished"))
	else:
		push_warning("[SceneHandler] EnemySpawner missing 'wave_finished' signal.")


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Space_Button"):
		waiting_to_start = true
	if waiting_to_start and get_tree() != null and get_tree().paused:
		if Input.is_action_just_pressed(start_resume_action):
			waiting_to_start = false
			print("[SceneHandler] Start key pressed. Beginning first wave. This is from the key")
			get_tree().paused = false
			_show_start_ui(false)
			call_deferred("_start_next_wave")


func _on_start_pressed() -> void:
	if get_tree() != null and get_tree().paused:
		waiting_to_start = true
		print("[SceneHandler] Start button pressed. Beginning first wave. this is from the button")
		get_tree().paused = false
		_show_start_ui(false)
		call_deferred("_start_next_wave")
		Player.pause_round = false


func _on_pause_pressed() -> void:
	# Pause button forces pause and shows start UI
	if get_tree() != null:
		get_tree().paused = true
		Player.pause_round = true


func _start_next_wave() -> void:
	if running_wave:
		return
	if current_wave_index >= wave_files.size():
		print("[SceneHandler] All waves complete.")
		return

	if enemy_spawner == null:
		push_error("[SceneHandler] Cannot start wave — EnemySpawner missing.")
		call_deferred("_ensure_enemy_spawner")
		return

	var wave_res: Resource = wave_files[current_wave_index]
	var wave_arr: Array = _extract_array_from_wave(wave_res)

	if wave_arr == null or typeof(wave_arr) != TYPE_ARRAY or wave_arr.is_empty():
		push_warning("[SceneHandler] Wave %d empty or invalid — skipping." % (current_wave_index + 1))
		current_wave_index += 1
		call_deferred("_start_next_wave")
		return

	running_wave = true
	print("[SceneHandler] ▶️ Starting Wave %d: %s" % [current_wave_index + 1, str(wave_arr)])
	# call spawn on spawner
	if enemy_spawner.has_method("spawn_wave"):
		enemy_spawner.spawn_wave(wave_arr)
	else:
		push_error("[SceneHandler] EnemySpawner lacks 'spawn_wave' method.")
		running_wave = false


func _on_wave_finished() -> void:
	# called by EnemySpawner when all enemies cleared
	if not running_wave:
		return

	print("[SceneHandler] 🏁 Wave %d finished." % (current_wave_index + 1))
	running_wave = false
	current_wave_index += 1

	if current_wave_index >= wave_files.size():
		print("[SceneHandler] 🏆 All waves complete!")
		# optional: show start UI disabled or final screen
		_show_start_ui(false)
		return

	if pause_between_waves_enabled:
		await _pause_and_wait_resume()
	else:
		call_deferred("_start_next_wave")


func _pause_and_wait_resume() -> void:
	if get_tree() == null:
		return

	print("[SceneHandler] ⏸️ Pausing between waves for tower placement.")
	get_tree().paused = true
	_show_start_ui(true)

	var use_timeout := pause_timeout > 0.0
	var deadline := 0.0
	if use_timeout:
		deadline = Time.get_ticks_msec() / 1000.0 + pause_timeout

	while get_tree() != null and get_tree().paused:
		await get_tree().create_timer(0.1).timeout
		# same key or start button resumes
		if Input.is_action_just_pressed(start_resume_action):
			print("[SceneHandler] ▶️ Resumed by player (key).")
			get_tree().paused = false
			_show_start_ui(false)
			break
		# check start button pressed (if UI is used)
		if start_button and start_button.is_pressed():
			print("[SceneHandler] ▶️ Resumed by player (button).")
			get_tree().paused = false
			_show_start_ui(false)
			break

	# small delay to let unpause take effect
	await get_tree().create_timer(0.05).timeout
	call_deferred("_start_next_wave")


# === Helper: show/hide start/pause UI ===
func _show_start_ui(show: bool) -> void:
	if start_button != null:
		start_button.visible = show
	if pause_button != null:
		pause_button.visible = not show


# === Helper: extract array from .tres wave resource (guaranteed Array) ===
func _extract_array_from_wave(res: Resource) -> Array:
	if res == null:
		return []
	# common keys
	var keys := ["enemies", "data", "wave", "values"]
	for key in keys:
		if res.has_method("get"):
			var v = res.get(key)
			if typeof(v) == TYPE_ARRAY:
				return v.duplicate(true)
	# fallback: scan exported properties
	if res.has_method("get_property_list"):
		for p in res.get_property_list():
			var pname = String(p["name"])
			var v2 = res.get(pname)
			if typeof(v2) == TYPE_ARRAY:
				return v2.duplicate(true)
	return []


# === Helper: recursive find node in subtree that has a given method ===
func _find_node_with_method(from_node: Node, method_name: String) -> Node:
	if from_node == null:
		return null
	if from_node.has_method(method_name):
		return from_node
	for i in range(from_node.get_child_count()):
		var c = from_node.get_child(i)
		var found = _find_node_with_method(c, method_name)
		if found != null:
			return found
	return null
