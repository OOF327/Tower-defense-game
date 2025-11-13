extends Sprite2D
@onready var first_progress_ratio = get_node("/root/SceneHandler/Spigetti")
@onready var money_label = get_node("/root/SceneHandler/Label_Control/MONEY")
@onready var game_world = get_node("/root/SceneHandler")  # <-- main world, not the shop
@onready var level_0 = game_world.get_node("Level_0")     # can place on
@onready var level_1 = game_world.get_node("Level_1")
var follow_mouse := false

var green_tank_scene : PackedScene

func _ready() -> void:
	visible = false
	var progress_ratio = first_progress_ratio.text

func _process(delta: float) -> void:
	if follow_mouse:
		var mouse_pos = get_global_mouse_position()
		var can_place = false
		global_position = get_global_mouse_position()
		if level_0 and level_1:
			var cell_0 = level_0.local_to_map(level_0.to_local(mouse_pos))
			var cell_1 = level_1.local_to_map(level_1.to_local(mouse_pos))

			var tile_0 = level_0.get_cell_source_id(0, cell_0)
			var tile_1 = level_1.get_cell_source_id(0, cell_1)

			# can place if Level_0 has a tile and Level_1 does NOT
			can_place = tile_0 != -1 and tile_1 == -1
		if Input.is_action_just_pressed("right_click"):
			follow_mouse = false
			var new_tower = green_tank_scene.instantiate()
			game_world.add_child(new_tower)   # <-- add to world, not shop
			new_tower.global_position = global_position
			visible = false

func _on_green_tank_button_pressed() -> void:
	if Player.money >= 200:
		follow_mouse = true
		visible = true
		Player.money -= 200
		money_label.text = "Money : $" + str(Player.money)
		green_tank_scene = preload("res://Green_tank.tscn")
	pass # Replace with function body.
