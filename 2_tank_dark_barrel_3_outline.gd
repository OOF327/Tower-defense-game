extends Sprite2D

@onready var first_progress_ratio = get_node("/root/SceneHandler/Spigetti")
@onready var look = get_node("/root/SceneHandler/Long/PathFollow2D/BluePlane")
@onready var money_label = get_node("/root/SceneHandler/Label_Control/MONEY")
@onready var game_world = get_node("/root/SceneHandler")  # <-- main world, not the shop

var follow_mouse := false
var green_tank_scene : PackedScene

func _ready() -> void:
	visible = false
	var progress_ratio = first_progress_ratio.text

func _process(delta: float) -> void:
	if follow_mouse:
		global_position = get_global_mouse_position()
		if Input.is_action_just_pressed("right_click"):
			follow_mouse = false
			var new_tower = green_tank_scene.instantiate()
			game_world.add_child(new_tower)   # <-- add to world, not shop
			new_tower.global_position = global_position
			visible = false

func _on_black_tank_button_pressed() -> void:
	if Player.money >= 1200:
		follow_mouse = true
		visible = true
		Player.money -= 1200
		money_label.text = "Money : $" + str(Player.money)
		green_tank_scene = preload("res://Black_Tank.tscn")
