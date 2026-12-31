extends StateMachine
class_name PlayerStateMachine

const STATES_NAMES := {
	"FALL": "fallplayerstate",
	"RUN": "runplayerstate",
	"IDLE": "idleplayerstate",
	"JUMP": "jumpplayerstate",
	"DASH": "dashplayerstate",
	"SHOOT": "shootplayerstate"
}

var GRAVITY = [
	WorldGravity.Gravity.DOWN,
	WorldGravity.Gravity.UP,
	WorldGravity.Gravity.LEFT,
	WorldGravity.Gravity.RIGHT,
]

var c = 0;

var player: MainPlayer
var player_animation_manager: StateAnimationManager;

func _ready() -> void:
	super._ready()

func init(actor: BaseActor, animation_manager: StateAnimationManager):
	super.init(actor, animation_manager)
	player = actor as MainPlayer
	# link jump buffer timer
	player_animation_manager = animation_manager

func _process(delta: float) -> void:
	player.update_player_position()
	super._process(delta);

func _physics_process(delta):
	var player_direction = get_direction()
	# Global transitions
	if not player.is_on_floor():
		apply_gravity(delta)
		if current_state.name.to_lower() != STATES_NAMES.FALL && player.normal_velocity.y >= 0:
			change_state(STATES_NAMES.FALL)
	super._physics_process(delta)
	
	if player_direction != 0 && get_current_state() != STATES_NAMES.DASH:
		player_animation_manager.flip_animation_horizontal(false if player_direction > 0 else true)
	player.move_and_slide()

func change_state(new_state: String) -> void:
	super.change_state(new_state);
	if(player):
		player.move_and_slide()

func get_direction() -> float:
	var player_direction: float = Input.get_axis("move_left", "move_right")
	return player_direction;

func apply_gravity(delta) -> void:
	var velocity = player.normal_velocity;
	if velocity.y <= 0:
		velocity.y += player.neagtive_gravity * delta
	else:
		velocity.y += player.positive_gravity * delta
		velocity.y = clamp(velocity.y, -INF, player.max_fall_speed)
	player.normal_velocity = velocity

func get_grounded_state() -> String:
	if Input.is_action_pressed("shoot"):
		return STATES_NAMES.SHOOT
	else:
		return STATES_NAMES.IDLE

func _input(event):
	if(player.dash_timer && player.dash_timer.time_left > 0 && (event.is_action_pressed("move_left") || event.is_action_pressed("move_right"))):
		player.dash_timer.stop()
		change_state(STATES_NAMES.DASH)
		return;
	if(event.is_action_pressed("change_gravity")):
		c = (c + 1) % 4;
		player.world.change_gravity(GRAVITY[c])
	# handle dead player here to return
	if(event.is_action_pressed("jump")):
		player.jump_buffer_timer.start();
	super._input(event);
