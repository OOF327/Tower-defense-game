extends Control
@onready var restart_scene = load("res://Lose_screen.tscn")
func _ready() -> void:
	pass
	var lives_label = get_node("/root/SceneHandler/Label_Control/Lives")
	var money_label = get_node("/root/SceneHandler/Label_Control/MONEY")
	Player.lives = 100
	Player.money = 240
	money_label.text = "Money :$" + str(Player.money)
	lives_label.text =  "Lives: " + str(Player.lives)
#when scene handler is reloaded, call the ready function again and add lives to this and make sure that it is set 2 100 ever time the scene resets


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var money_label = get_node("/root/SceneHandler/Label_Control/MONEY")
	##if bullet connect with plane and plane.health = 0:
	money_label.text = "Money :$" + str(Player.money)
	if Player.lives <= 0:
		var new_scene = restart_scene.instantiate()
		add_child(new_scene)
		get_tree().paused = true
		
	pass
# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#var money_label = get_node("/root/SceneHandler/Control/MONEY")
	#Player.money = 240
	#money_label.text = "Money :$" + str(Player.money)
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	pass
	#var money_label = get_node("/root/SceneHandler/Control/MONEY")
	#Player.money += 2
	#money_label.text = "Money :$" + str(Player.money)
