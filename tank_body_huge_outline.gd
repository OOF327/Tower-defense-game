extends Sprite2D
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
			var new_tower = duplicate()
			get_parent().add_child(new_tower)
			new_tower.global_position = global_position
			visible = false
	#global_position = get_global_mouse_position()
	if Player.lives <= 0:
		pass
	#global_position= get_global_mouse_position()
#func place_tower( ) -> void:
	#var new_tower = tower_scene.instantiate()
	#get_tree().current_scene.add_child(new_tower)
	#new_tower.global_position = global_position
func _on_black_tank_button_pressed() -> void:
	if Player.money >=1200:
		follow_mouse = true
		visible = true
	#add_child(self)
	#add_child(self)
	#get_child(1).global_position = get_global_mouse_position()
#"""extends Sprite2D

#var follow_mouse := false  # flag to track if sprite should follow the mouse

#func _ready() -> void:


#func _process(delta: float) -> void:
#	if follow_mouse:
#		global_position = get_global_mouse_position()

# This is called when the button is pressed (connect your button's "pressed" signal to this function)
#func _on_black_tank_button_pressed() -> void:
#	follow_mouse = true"""
