extends Node

class_name WorldGravity

var _current_gravity: Vector2 = Vector2.DOWN;
signal gravity_changed(new_gravity: Vector2)
enum Gravity { UP, DOWN, LEFT, RIGHT }

func change_gravity(dir: Gravity) -> void:
	var previous_gravity = _current_gravity
	match dir:
		Gravity.UP:
			_current_gravity = Vector2.UP
		Gravity.DOWN:
			_current_gravity = Vector2.DOWN
		Gravity.LEFT:
			_current_gravity = Vector2.LEFT
		Gravity.RIGHT:
			_current_gravity = Vector2.RIGHT
	
	if previous_gravity != _current_gravity:
		gravity_changed.emit(_current_gravity)

func normal_horizontal_velocity(speed: float) -> Vector2:
	return Vector2(_current_gravity.y, -_current_gravity.x) * speed

func normal_vertical_velocity(speed: float) -> float:
	return _current_gravity.y * speed

func gravity(intensity: float) -> Vector2:
	return _current_gravity * intensity


func to_player_velocity(velocity: Vector2) -> Vector2:
	var down = _current_gravity
	var right = Vector2(down.y, -down.x)

	return Vector2(velocity.dot(right), velocity.dot(down))

func get_gravity() -> Vector2:
	return _current_gravity

func to_world_velocity(velocity: Vector2) -> Vector2:
	var down = _current_gravity
	var right = Vector2(down.y, -down.x)

	return right * velocity.x + down * velocity.y
