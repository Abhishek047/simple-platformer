extends PlayerState

class_name ShootRunPlayerState
var landed_from_fall: bool = false

func _ready() -> void:
	pass

func onEnter():
	animation_manager.onPlay('run-shoot');
	landed_from_fall = state_machine.last_state == "fallplayerstate"
	pass

func updatePhysics(delta: float) -> void:
	var direction = player.get_direction()
	var acceleration: float = player.acceleration
	var velocity = player.normal_velocity
	if landed_from_fall:
		acceleration = player.acceleration * 0.4;
	
	if player.can_shoot:
		player.add_bullet()
	
	if direction != 0 and sign(velocity.x) != direction:
		acceleration = player.air_turn_acceleration
	
	if Input.is_action_just_released("shoot"):
		state_machine.change_state('runplayerstate')
	
	if direction == 0:
		print(state_machine.get_grounded_state())
		state_machine.change_state(state_machine.get_grounded_state())
		return;
	
	velocity.x = move_toward(velocity.x, player.max_ground_speed * 0.85 * direction, player.acceleration * delta * abs(direction))
	if abs(velocity.x) >= player.max_ground_speed * 0.9:
		landed_from_fall = false
	player.normal_velocity = velocity

func handleInput(input: InputEvent) -> void:
	if input.is_action_pressed("jump"):
		state_machine.change_state('jumpplayerstate')

func onExit(_next_state: String):
	pass
