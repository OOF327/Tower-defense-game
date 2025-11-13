extends Sprite2D

@onready var look = get_node("/root/SceneHandler/Short/PathFollow2D/TowerDefenseTile272")
@onready var look_2 = get_node("/root/SceneHandler/Long/PathFollow2D/BluePlane")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	look_at(look_2.global_position)
	rotate(1.5708)
