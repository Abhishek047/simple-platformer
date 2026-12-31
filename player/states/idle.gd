extends PlayerState

class_name IdlePlayerState

func onEnter():
	animation_manager.onPlay(animation_name)
	pass

func updatePhysics(delta: float) -> void:
	var move_direction = Input.get_axis("move_left", "move_right")
	var velocity = player.normal_velocity;
	if(move_direction == 0.0):
		var friction = player.friction * 2 if state_machine.last_state == "fallplayerstate" else player.friction;
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		player.normal_velocity = velocity
	else:
		state_machine.change_state('runplayerstate')
	

func handleInput(input: InputEvent) -> void:
	if input.is_action_pressed("dash"):
		player.dash_timer_start();
	elif input.is_action_pressed("shoot"):
		state_machine.change_state("shootplayerstate")
	elif input.is_action_pressed("move_left") or input.is_action_pressed("move_right"):
		state_machine.change_state('runplayerstate')
	elif input.is_action_pressed("jump"):
		state_machine.change_state('jumpplayerstate')
	pass
