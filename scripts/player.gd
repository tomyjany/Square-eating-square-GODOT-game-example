extends CharacterBody2D

const SPEED := 260.0
const PLAYER_SIZE := Vector2(32.0, 32.0)
const START_POSITION := Vector2(400.0, 300.0)
const PLAYFIELD_SIZE := Vector2(800.0, 600.0)

func _ready() -> void:
	reset_to_start()

func _physics_process(_delta: float) -> void:
	var direction := Vector2.ZERO

	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction.x += 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		direction.y += 1.0

	velocity = direction.normalized() * SPEED
	move_and_slide()
	_clamp_to_playfield()

func reset_to_start() -> void:
	global_position = START_POSITION
	velocity = Vector2.ZERO

func _clamp_to_playfield() -> void:
	var half_size := PLAYER_SIZE * 0.5
	global_position.x = clampf(global_position.x, half_size.x, PLAYFIELD_SIZE.x - half_size.x)
	global_position.y = clampf(global_position.y, half_size.y, PLAYFIELD_SIZE.y - half_size.y)
