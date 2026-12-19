extends Node

class_name WorldGravity

var current_gravity: Vector2 = Vector2.DOWN;

enum Gravity { UP, DOWN, LEFT, RIGHT }

func change_gravity(dir: Gravity) -> void:
	match dir:
		Gravity.UP:
			current_gravity = Vector2.UP
		Gravity.DOWN:
			current_gravity = Vector2.DOWN
		Gravity.LEFT:
			current_gravity = Vector2.LEFT
		Gravity.RIGHT:
			current_gravity = Vector2.RIGHT

func normal_horizontal_velocity(speed: float) -> Vector2:
	return Vector2(current_gravity.y, -current_gravity.x) * speed

func normal_vertical_velocity(speed: float) -> float:
	return current_gravity.y * speed

func gravity(intensity: float) -> Vector2:
	return current_gravity * intensity


func to_player_velocity(velocity: Vector2) -> Vector2:
	var down = current_gravity
	var right = Vector2(down.y, -down.x)

	return Vector2(velocity.dot(right), velocity.dot(down))

func to_world_velocity(velocity: Vector2) -> Vector2:
	var down = current_gravity
	var right = Vector2(down.y, -down.x)

	return right * velocity.x + down * velocity.y
