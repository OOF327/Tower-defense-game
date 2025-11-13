extends Node
#@onready var money_label = get_node("/root/SceneHandler/MONEY")
@onready var panel_label = get_node("/root/SceneHandler/TBC/Panel")
var lives = 100
var money = 240
var release = false
var release_esc = false
var pause_round = false
#func _reset_game_state():
#	Player.money = 240
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	#var money_label = get_node("/root/SceneHandler/Label_Control/MONEY")
	#Player.money = 240
	#money_label.text = "Money :$" + str(money)
#when scene handler is reloaded, call the ready function again and add lives to this and make sure that it is set 2 100 ever time the scene resets


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	#var money_label = get_node("/root/SceneHandler/Label_Control/MONEY")
	##if bullet connect with plane and plane.health = 0:
	#Player.money +=1
	#money_label.text = "Money :$" + str(money)
	
