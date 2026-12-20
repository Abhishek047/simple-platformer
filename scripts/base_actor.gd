extends CharacterBody2D
class_name BaseActor
#@export detectors: Node2D;

@onready var world: WorldGravity = get_tree().get_first_node_in_group("world") as WorldGravity


func flip_detectors() -> void:
	# if any detectors for the actor flip them if required
	pass
