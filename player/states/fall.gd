extends PlayerState

class_name FallPlayerState

func onEnter():
	animation_manager.onPlay(animation_name)
	if should_start_coyote():
		player.coyote_timer.start()
	pass

func updatePhysics(delta: float) -> void:
	var direction = player.get_direction()
	var velocity = player.normal_velocity
	velocity.x = move_toward(velocity.x, player.max_air_speed * direction, player.acceleration * delta * abs(direction))
	player.normal_velocity = velocity
	if player.is_on_floor():
		if player.jump_buffer_timer.time_left > 0.0:
			state_machine.change_state('jumpplayerstate');
			return
		if direction != 0:
			state_machine.change_state('runplayerstate')
		else:
			state_machine.change_state(state_machine.get_grounded_state())

func handleInput(_input: InputEvent) -> void:
	if(_input.is_action_pressed("jump")):
		if should_start_coyote() && player.coyote_timer.time_left > 0.0:
			player.coyote_timer.stop();
			player.normal_velocity.y = 0
			state_machine.change_state('jumpplayerstate');

func onExit(_next_state: String):
	player.jump_buffer_timer.stop();
	player.coyote_timer.stop();

func should_start_coyote() -> bool:
	return state_machine.last_state == "idleplayerstate" || state_machine.last_state == "runplayerstate"
