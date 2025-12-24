extends CharacterBody2D

#Declare Player Speed
@export var speed = 400
@export var jump_power = -500
#Declare Speed Multipliers
@export var crouch_multiplier = .5
@export var sprint_multiplier = 1.6
#Declare Screen Size
var screen_size
var is_sprinting
var is_crouching

func _ready() -> void:
	is_sprinting = false
	is_crouching = false
	pass

func _physics_process(delta: float) -> void:

	# Call to movement modify logic
	player_has_modified_movement()
	# Call to falling logic
	player_falling(delta)
	# Call to running logic
	player_running(delta)
	# Call to jumping logic
	player_jumping(delta)

	move_and_slide()

## Process player falling logic
func player_falling(delta: float) -> void:
	if !is_on_floor():
		velocity += get_gravity() * delta

## Process player jumping logic
func player_jumping(delta: float) -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		match player_movement_modifiers():
			[false, false]:
				# not sprinting or crouching
				velocity.y = jump_power
			[true, false]:
				velocity.y = jump_power * sprint_multiplier
			[false, true]:
				velocity.y = jump_power * crouch_multiplier
			[true, true]:
				is_sprinting = false
				is_crouching = false
				velocity.y = jump_power

## Process player running logic
func player_running(delta: float) -> void:
	var direction = Input.get_axis("move_left", "move_right")
	
	if direction:
		# player_movement_modifiers() = [is_sprinting, is_crouching]
		match player_movement_modifiers():
			[false, false]:
				# not sprinting or crouching
				velocity.x = direction * speed
			[true, false]:
				# is_sprinting == true
				velocity.x = direction * speed * sprint_multiplier
			[false, true]:
				# is_crouching == true
				velocity.x = direction * speed * crouch_multiplier
			[true, true]:
				# both are true
				print_debug("tried moving while crouched and sprinting")
				is_sprinting = false
				is_crouching = false
				velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

## Modifies player movement modifiers
func player_has_modified_movement() -> void:
	if Input.is_action_pressed("crouch"):
		is_crouching = true
	else:
		is_crouching = false
	if Input.is_action_pressed("sprint"):
		is_sprinting = true
	else:
		is_sprinting = false

## Check player movement modifiers [is_sprinting, is_crouching]
func player_movement_modifiers() -> Array:
	return [is_sprinting, is_crouching]
