extends PlayerState

class_name ShootPlayerState
# var landed_from_fall: bool = false

func _ready() -> void:
	pass

func onEnter():
	animation_manager.onPlay('shoot');
	# landed_from_fall = state_machine.last_state == "fallplayerstate"
	pass

func updatePhysics(_delta: float) -> void:
	var direction = player.get_direction()
	
	if player.can_shoot:
		player.add_bullet()
		
	if Input.is_action_just_released("shoot"):
		state_machine.change_state('idleplayerstate')	
	
	if direction == 0:
		return;

func handleInput(input: InputEvent) -> void:
	if input.is_action_pressed("move_left") or input.is_action_pressed("move_right"):
		state_machine.change_state('runplayerstate')
	elif input.is_action_pressed("jump"):
		state_machine.change_state('jumpplayerstate')
	pass

func onExit(_next_state: String):
	pass
