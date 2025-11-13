extends Sprite2D
@onready var first_progress_ratio = get_node("/root/SceneHandler/Spigetti")
@onready var look = get_node("/root/SceneHandler/Long/PathFollow2D/BluePlane")

var plane;
var loc;
var follow_mouse : = false
#var tower_scene : PackedScene = preload("res://Black_Tank.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if follow_mouse:
		global_position = get_global_mouse_position()
		if Input.is_action_just_pressed("right_click"):
			follow_mouse = false
			visible = false
	if Player.lives <= 0:
		pass
func _on_black_tank_button_pressed() -> void:
	if Player.money >=1200:
		follow_mouse = true
		visible = true
