extends CharacterBody2D

@export var walk_speed: float = 180.0
@export var run_speed: float = 260.0
@export var jump_velocity: float = -420.0
@export var gravity: float = 980.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _jump_was_pressed := false

func _ready() -> void:
	sprite.play("idle")


func _physics_process(delta: float) -> void:
	var jump_pressed := _jump_pressed()
	if not is_on_floor():
		velocity.y += gravity * delta

	if is_on_floor() and jump_pressed and not _jump_was_pressed:
		velocity.y = jump_velocity
	_jump_was_pressed = jump_pressed

	var direction := _horizontal_input()
	var speed := run_speed if _run_pressed() else walk_speed
	velocity.x = direction * speed

	if direction != 0.0:
		sprite.flip_h = direction < 0.0

	_update_animation(direction)
	move_and_slide()
	global_position.x = clampf(global_position.x, 80.0, 1072.0)


func _horizontal_input() -> float:
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	return (1.0 if right else 0.0) - (1.0 if left else 0.0)


func _jump_pressed() -> bool:
	return Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_SPACE)


func _run_pressed() -> bool:
	return Input.is_physical_key_pressed(KEY_SHIFT)


func _update_animation(direction: float) -> void:
	var next_animation := "jump" if not is_on_floor() else "idle"
	if is_on_floor() and direction != 0.0:
		next_animation = "run" if _run_pressed() else "walk"
	if sprite.animation != next_animation:
		sprite.play(next_animation)
