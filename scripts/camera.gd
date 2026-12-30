extends Camera2D

class_name PlayerFollowCamera

@onready var world: WorldGravity = get_tree().get_first_node_in_group("world") as WorldGravity

@export var tilemap: TileMapLayer

var map_start: Vector2
var map_end: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ignore_rotation = false
	rotation_smoothing_enabled = true
	rotation_smoothing_speed = 5.0
	world.gravity_changed.connect(_on_gravity_changed)
	var bounds = tilemap.get_used_rect()
	var tile_size = tilemap.tile_set.tile_size
	map_start = tilemap.to_global(Vector2(bounds.position * tile_size))
	map_end = tilemap.to_global(Vector2(bounds.end * tile_size))
	

func _on_gravity_changed(_new_gravity: Vector2) -> void:
	# clamp logic if required
	pass
