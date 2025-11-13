extends Control
@onready var Exit_button = get_node("/root/tower_pop_up_window/Exit Tower Button")

@onready var Tower_button = get_node("/root/SceneHandler/Control/Tower button")

var current_tower: Node2D = null
@onready var part_1_black_tank = get_node("/root/Tower_pop_up_window/Control/ColorRect/Black Tank Button/Black Tank/TankBodyHugeOutline")
@onready var part_4_black_tank = get_node("/root/tower_pop_up_window/1TankDarkBarrel3Outline")
@onready var part_3_black_tank = get_node("/root/tower_pop_up_window/2TankDarkBarrel3Outline")
@onready var part_2_black_tank = get_node("/root/tower_pop_up_window/TankBodyHuge")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("M-key") and Player.release == true:
		Tower_button.show()
		queue_free()
		Player.release = false
	if current_tower:
		current_tower.global_position = get_global_mouse_position()


func _on_timer_timeout() -> void:
	queue_free()


func _on_black_tank_button_pressed() -> void:
	pass
	#print("w")
	#if part_1_black_tank and current_tower == null :
	#	current_tower = part_1_black_tank.duplicate()
	#	add_child(current_tower)
	#	print("w")


func _on_exit_tower_button_pressed() -> void:
	Tower_button.show()
	queue_free()
	# these will be assigned in _ready() with safe lookups
