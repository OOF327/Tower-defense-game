extends PathFollow2D
var speed =0.000008709060356
signal reached_end
@onready var lives_label = get_node("/root/SceneHandler/Label_Control/Lives")
@onready var progress_ratio_label = get_node("/root/SceneHandler/Spigetti")
@onready var diff_plane = get_node("BluePlane")
func _ready() -> void:
	progress_ratio_label.text ="Progress Ratio" + str(progress_ratio)
	pass
# Called when the node enters the scene tree for the first time.
func _process(delta: float) -> void:
	# progress_ratio= speed * delta # Old code that wa not functioning properly
	# Hey Ben! This is the corrected code that should make your tank move along the path!
	# We were never *adding* the new speed to the progress ratio, so we just kept setting it to the 1*delta!
	# That's why the tank never moved.
	# -Quinn
	lives_label.text = "Lives: " + str(Player.lives)
	progress_ratio += speed / delta
	progress_ratio_label.text ="Progress Ratio" + str(progress_ratio)
	if progress_ratio >= 1.0: # my pc needed to change that number- the one that is true is 3387
		queue_free()
		Player.lives -=10
		emit_signal("reached_end")
	if Player.pause_round == true:
		get_tree().paused = true
		#lives_label.text = str(Player.lives)
