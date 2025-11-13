extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().paused = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Esc_Button") and Player.release_esc == true:
		get_tree().paused = false
		queue_free()
		Player.release_esc = false


func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")


func _on_return_pressed() -> void:
	get_tree().paused = false
	queue_free()
