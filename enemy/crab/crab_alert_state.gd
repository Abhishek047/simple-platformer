extends EnemyState

class_name CrabAlertState
var crab: CrabEnemy
var player
var cooldown_timer: Timer;
var move_delta = 50;
var attack_state = "crabattackstate";
var idle_state = "crabidlestate";

func initActor(main_player: BaseActor):
	crab = main_player as CrabEnemy
	_init_cooldown_timer();

func onEnter():
	player = get_tree().get_nodes_in_group('player')[0] as CharacterBody2D
	animation_manager.onPlay(animation_name)
	crab.can_walk = true
	crab.group_detector.change_active_detector('alert')
	cooldown_timer.wait_time = crab.attack_cooldown if state_machine.last_state == attack_state else 0.3
	cooldown_timer.start()
	if state_machine.last_state != attack_state:
		enemy_alert_shader_update(true)

func onExit(next_state: String):
	if(next_state != attack_state):
		crab.group_detector.change_active_detector('patrol')
		enemy_alert_shader_update(false)
	crab.update_current_patrol_point()
	crab.can_walk = false;

func _init_cooldown_timer() -> void:
	cooldown_timer = Timer.new();
	cooldown_timer.wait_time = 1;
	cooldown_timer.one_shot = true;
	cooldown_timer.timeout.connect(handle_next_action)
	add_child(cooldown_timer)

func handle_next_action() -> void:
	var in_sight = crab.group_detector.get_in_sight();
	if (in_sight):
		state_machine.change_state(attack_state)
	else:
		state_machine.change_state(idle_state)

func enemy_alert_shader_update(is_angry: bool) -> void:
	var tween = create_tween();
	var from = 0.0 if is_angry else 1.0;
	var to = 1.0 if is_angry else 0.0;
	tween.tween_method(crab.angry_shader_value, from, to, 0.5);
	

func updatePhysics(delta: float) -> void:
	crab.check_player_direction()
	# here make it move to ward the player by still keeping a delta between them
	crab.velocity.x = move_toward(crab.velocity.x, 0, crab.SPEED * delta)
