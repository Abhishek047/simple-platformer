extends PlayerState

class_name DashPlayerState

var dash_direction = 0;
var apply_friction: bool = false;

func onEnter():
	apply_friction = false;
	dash_direction = player.get_direction();
	var facing_left = player.is_facing_left();
	var dashing_back: bool = (dash_direction < 0 and not facing_left) or (dash_direction > 0 and facing_left)
	var animation_direction = "-back" if dashing_back else "-front"
	animation_manager.onPlay(animation_name + animation_direction)
	animation_manager.animation_sprite_2d.frame_changed.connect(_on_frame_change)
	animation_manager.animation_sprite_2d.animation_finished.connect(_on_dash_complete)
	pass

func updatePhysics(delta: float) -> void:
	var velocity = player.normal_velocity;
	if apply_friction:
		var friction = player.friction * 1.2
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		pass
	else:
		velocity.x = move_toward(velocity.x, player.dash_speed * dash_direction, player.acceleration * delta * abs(dash_direction))
	player.normal_velocity = velocity

func _on_frame_change() -> void:
	if(animation_manager.animation_sprite_2d.frame == 6):
		apply_friction = true
	elif (animation_manager.animation_sprite_2d.frame == 2):
		player.add_bullet(true)
	elif(animation_manager.animation_sprite_2d.frame == 7 && player.player_will_move()):
		animation_manager.animation_sprite_2d.stop()
		_on_dash_complete()

func _on_dash_complete() -> void:
	var direction = player.get_direction()
	var velocity = player.normal_velocity;
	velocity.x = 0;
	player.normal_velocity = velocity
	animation_manager.animation_sprite_2d.frame_changed.disconnect(_on_frame_change)
	animation_manager.animation_sprite_2d.animation_finished.disconnect(_on_dash_complete)
	if direction != 0:
		state_machine.change_state('runplayerstate')
	else:
		state_machine.change_state('idleplayerstate')
