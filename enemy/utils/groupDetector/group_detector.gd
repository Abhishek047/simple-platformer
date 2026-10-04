class_name GroupDetector
extends Area2D
 
@export var group_name: StringName
@export var active_detector_name: StringName
@export var shoot_sight: RayCast2D
 
signal custom_body_entered(body: Node2D)
signal custom_body_exited(body: Node2D)
var active_detector: String;
var detectors:Dictionary[String, CollisionShape2D] = {}
var _is_near: bool = false;
var _was_in_sight: bool = false;
var _group_body: Node2D;
 
func _ready() -> void:
	shoot_sight.enabled = false
	for i in get_children().size():
		var child = get_child(i);
		if child is CollisionShape2D:
			detectors[child.name] = child;
			if child.name != active_detector_name:
				child.set_deferred("disabled", true)
			else:
				active_detector = child.name
				print(child.name, " is active detector")
	body_entered.connect(_on_area_body_entered)
	body_shape_exited.connect(_on_area_body_shape_exited)
 
func _physics_process(_delta: float) -> void:
	if _is_near && _group_body:
		var hitting = update_sight_ray()
		if(hitting && !_was_in_sight):
			_was_in_sight = true;
			custom_body_entered.emit(_group_body)
		if(_was_in_sight && !hitting):
			_was_in_sight = false

func get_in_sight() -> bool:
	return _was_in_sight

func update_sight_ray() -> bool:
	if(_group_body):
		shoot_sight.target_position = shoot_sight.to_local(_group_body.global_position + Vector2(0, -16))
		shoot_sight.force_raycast_update()
	return shoot_sight.is_colliding() and shoot_sight.get_collider() == _group_body
 
func change_active_detector(new_active_detector: String) -> void:
	if not detectors.has(new_active_detector):
		return
	# condition added so every time change detector is only called if the detector change
	if active_detector.to_lower() == new_active_detector.to_lower():
		return
	if active_detector and detectors.has(active_detector):
		detectors[active_detector].set_deferred("disabled", true)
	detectors[new_active_detector].set_deferred("disabled", false)
	active_detector = new_active_detector
 
func get_body_direction() -> Vector2:
	if _group_body == null:
		return Vector2.ZERO
	var dx = _group_body.global_position.x - global_position.x
	if abs(dx) < 8:
		return Vector2.ZERO
	return Vector2.RIGHT if dx > 0 else Vector2.LEFT
 
func _on_area_body_entered(body: Node2D) -> void:
	if body.is_in_group(group_name):
		_is_near = true
		_group_body = body;
 
 
func _on_area_body_shape_exited(_body_rid: RID, body: Node2D, _body_shape_index: int, local_shape_index: int) -> void:
	if body == null or not body.is_in_group(group_name):
		return
	var owner_id = shape_find_owner(local_shape_index)
	var shape_node = shape_owner_get_owner(owner_id)
	if shape_node.name != active_detector:
		return
	print("exit call by ", shape_node.name)
	_is_near = false
	_group_body = null;
	_was_in_sight = false;
	custom_body_exited.emit(body)
