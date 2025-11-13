extends Sprite2D

@onready var look = get_node_or_null("") # optional placeholder — can be assigned later
@onready var look_2 = get_node_or_null("/root/blue_plane/Long/PathFollow2D/BluePlane")

func _process(delta: float) -> void:
	# choose which target to look at
	var target: Node2D = null

	if is_instance_valid(look):
		target = look
	elif is_instance_valid(look_2):
		target = look_2

	# if we have a valid target, rotate to face it
	if target:
		look_at(target.global_position)
		rotation += PI / 2.0  # adjust for sprite facing direction (90 degrees)
