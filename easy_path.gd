extends PathFollow2D
var speed =0.00001
signal reached_end
@onready var lives_label = get_node("/root/SceneHandler/Label_Control/Lives")
@onready var progress_ratio_label = get_node("/root/SceneHandler/Spigetti")
func _ready() -> void:
	pass
# Called when the node enters the scene tree for the first time.
func _process(delta: float) -> void:
	progress_ratio += speed / delta
	progress_ratio_label.text ="Progress Ratio" + str(progress_ratio)
	if progress_ratio >= 1.0: # my pc needed to change that number- the one that is true is 3387
		emit_signal("reached_end")
		queue_free()
		Player.lives -=1
	if Player.pause_round == true:
		get_tree().paused = true
		#lives_label.text = str(Player.lives)
