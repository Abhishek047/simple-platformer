extends BaseActor
class_name MainPlayer

var bullet = preload("uid://bcsot1titguwh")
var dark_shader = preload("uid://bx8v2ndwsr5wu")
@onready var muzzle: Marker2D = $Marker2D
@onready var jump_fx: AnimatedSprite2D = $"jump-fx"

@export var dash_distance = 150
@export var dash_time = 0.3
var dash_speed: float = dash_distance / dash_time
# jump height
@export var jump_height = 360
#gravity
@export var neagtive_gravity = 900
@export var positive_gravity = 1100

# max speed clamps
@export var max_ground_speed = 190
@export var max_air_speed = 200
@export var max_fall_speed = 700

@export var acceleration = 2500
@export var air_turn_acceleration = 3000

#fast turning
@export var air_acceleration = 1200
@export var turn_acceleration = 5000

@export var coyote_timer_value = 0.125
@export var jump_buffer_time_value = 0.1

# high friction to stop ASAP
@export var friction = 3000

# player state

# timers
var jump_buffer_timer: Timer
var coyote_timer: Timer;
var dash_timer: Timer;

# shoot cooldown timer
var cooldown_timer: Timer
var can_shoot: bool;

var state_machine: StateMachine
var animation_manager: StateAnimationManager
var base_muzzle_position: Vector2;
var gravity_was_changed: bool = false;
#var _gravity_timer: Timer;

var normal_velocity: Vector2:
	get:
		return world.to_player_velocity(velocity)
	set(value):
		velocity = world.to_world_velocity(value)

func _ready() -> void:
	base_muzzle_position = muzzle.position;
	Engine.time_scale = 1
	init_specs();
	# set animation manager and state machine
	for child in get_children():
		if(state_machine == null && child is StateMachine):
			state_machine = child
		if(animation_manager == null && child is StateAnimationManager):
			animation_manager = child
	
	world.gravity_changed.connect(_on_gravity_changed)
	state_machine.init(self, animation_manager)

func init_specs() -> void: 
	init_jump_fx();
	initliaise_dash_timer_timer();
	initialise_coyote_timer();
	initialise_jump_buffer();
	initliaise_cooldown_timer();
	#intitalise_gravity_timer();

func initialise_coyote_timer() -> void:
	coyote_timer = Timer.new();
	coyote_timer.one_shot = true;
	coyote_timer.wait_time = coyote_timer_value;
	add_child(coyote_timer);

#func intitalise_gravity_timer() -> void:
	#_gravity_timer = Timer.new();
	#_gravity_timer.one_shot = true;
	#_gravity_timer.wait_time = 0.1
	#add_child(_gravity_timer);
	#_gravity_timer.timeout.connect(_update_player_for_gravity)

func initliaise_cooldown_timer() -> void:
	cooldown_timer = Timer.new();
	cooldown_timer.wait_time = 0.2;
	cooldown_timer.one_shot = true;
	add_child(cooldown_timer)
	can_shoot = true
	cooldown_timer.timeout.connect(_on_cooldown_finished)


func initliaise_dash_timer_timer() -> void:
	dash_timer = Timer.new();
	dash_timer.wait_time = 0.3;
	dash_timer.one_shot = true;
	add_child(dash_timer)

func initialise_jump_buffer() -> void:
	jump_buffer_timer = Timer.new();
	jump_buffer_timer.one_shot = true;
	jump_buffer_timer.wait_time = jump_buffer_time_value;
	add_child(jump_buffer_timer);

func player_is_shooting() -> bool:
	return Input.is_action_pressed("shoot")

func player_will_move() -> bool:
	return Input.is_action_pressed("move_left") || Input.is_action_pressed("move_right")


func add_bullet(dash_fire: bool = false) -> void:
	var direction = get_direction()
	if(direction > 0):
		muzzle.position.x = base_muzzle_position.x
	elif(direction < 0):
		muzzle.position.x = -base_muzzle_position.x
	else:
		if is_facing_left():
			muzzle.position.x = -base_muzzle_position.x
		else:
			muzzle.position.x = base_muzzle_position.x
	var bullet_instance = bullet.instantiate() as Node2D;
	var bullet_x: int = 15 if dash_fire else 0
	var bullet_y:int = -3 if state_machine.get_current_state() == "shootplayerstate" else 2 if dash_fire else 0;
	print("bullet_y ", bullet_y)
	bullet_instance.global_position = muzzle.global_position + Vector2(bullet_x, bullet_y);
	bullet_instance.global_rotation = Vector2.DOWN.angle_to(world.get_gravity())
	bullet_instance.direction = direction if direction != 0 else -1 if is_facing_left() else 1
	get_tree().current_scene.add_child(bullet_instance)
	cooldown_timer.start();
	can_shoot = false

func _on_cooldown_finished() -> void:
	can_shoot = true

func get_direction() -> float:
	var direction: float = Input.get_axis("move_left", "move_right")
	return direction;

func is_facing_left() -> bool:
	return animation_manager.animation_sprite_2d.flip_h

func dash_timer_start() -> void:
	dash_timer.start()

func update_player_for_gravity() -> void:
	if(gravity_was_changed):
		var new_gravity = world.get_gravity();
		global_rotation = Vector2.DOWN.angle_to(new_gravity)
		gravity_was_changed = false;

func _on_gravity_changed(new_gravity: Vector2) -> void:
	up_direction = -new_gravity
	gravity_was_changed = true
	update_player_for_gravity()
	#_gravity_timer.start();

func update_player_position() -> void:
	var screen_position = get_global_transform_with_canvas().origin
	dark_shader.set_shader_parameter("player_position",screen_position)

func init_jump_fx():
	jump_fx.top_level = true
	jump_fx.hide()
	jump_fx.animation_finished.connect(jump_fx.hide)

func transition_to_shoot() -> void:
	if (Input.is_action_pressed("shoot")):
		state_machine.change_state("shootplayerstate")


func play_jump_fx():
	jump_fx.global_position = global_position
	jump_fx.global_rotation = global_rotation
	jump_fx.show()
	jump_fx.stop()
	jump_fx.play()
