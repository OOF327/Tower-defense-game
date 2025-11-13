extends Control
@onready var Towerbutton= get_node("/root/SceneHandler/Control/Tower button")
@export var display : float = 1
@onready var pop_up_scene = load("res://Tower_pop_up_window.tscn")
@onready var pause_scene = load("res://Pause_menu.tscn")

##var tween = get_tree().create_tween()
#@onready tween = $Tween
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().paused = true
	$Pause.hide()
func _on_Button_pressed():
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("M-key") and Player.release == false:
		var new_pop_up = pop_up_scene.instantiate()
		add_child(new_pop_up)
		$"Tower button".hide()
		Player.release = true
	if Input.is_action_just_pressed("Space_Button"):
		get_tree().paused = false
		$Pause.show()
		$Start.hide()
	if Input.is_action_just_pressed("Esc_Button") and Player.release_esc == false:
		var new_pause = pause_scene.instantiate()
		add_child(new_pause)
		get_tree().paused = true
		Player.release_esc = true


func _on_tower_button_pressed() -> void:
	var new_pop_up = pop_up_scene.instantiate()
	add_child(new_pop_up)
	$"Tower button".hide()
	#tween.stop()
#	tween.tween_property(color_rect,251,0,0.5)


func _on_start_pressed() -> void:
	get_tree().paused = false
	$Pause.show()
	$Start.hide()

func _on_pause_pressed() -> void:
	var new_pause = pause_scene.instantiate()
	add_child(new_pause)
	get_tree().paused = true
