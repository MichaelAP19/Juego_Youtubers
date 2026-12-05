extends CharacterBody2D

const ROCK_PROJECTILE := preload("res://Scenes/rock_projectile.tscn")

@export var walk_speed: float = 180.0
@export var run_speed: float = 260.0
@export var jump_velocity: float = -420.0
@export var gravity: float = 980.0
@export var max_health: int = 5

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var sfx_attack: AudioStreamPlayer = $SfxAttack
@onready var sfx_throw: AudioStreamPlayer = $SfxThrow
@onready var sfx_hurt: AudioStreamPlayer = $SfxHurt

var health: int
var _selected_character_id: String = "pink_monster"
var _jump_was_pressed := false
var _facing := 1.0
var _action := ""
var _action_time := 0.0
var _hurt_lock := 0.0
var _invulnerability := 0.0
var _dead := false
var _attack_area: Area2D
var _attack_shape: CollisionShape2D
var _health_bar: ProgressBar
var _game_over_layer: CanvasLayer


func _ready() -> void:
	add_to_group("player")
	health = max_health
	_selected_character_id = GameManager.selected_character
	var character_folder := "1 Pink_Monster" if _selected_character_id == "pink_monster" else "3 Dude_Monster"
	var character_prefix := "Pink_Monster" if _selected_character_id == "pink_monster" else "Dude_Monster"
	_build_frames(character_folder, character_prefix)
	_build_attack_area()
	_build_hud()
	_update_hud()
	sprite.play("idle")


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_action_time = maxf(0.0, _action_time - delta)
	_hurt_lock = maxf(0.0, _hurt_lock - delta)
	_invulnerability = maxf(0.0, _invulnerability - delta)
	_attack_area.position.x = 13.0 * _facing
	_attack_area.monitoring = _action == "attack" and _action_time > 0.0
	if not is_on_floor():
		velocity.y += gravity * delta
	var direction := 0.0 if _hurt_lock > 0.0 else _horizontal_input()
	if direction != 0.0:
		_facing = signf(direction)
		sprite.flip_h = _facing < 0.0
	if _action == "slide":
		velocity.x = _facing * 520.0
		body_shape.scale.y = 0.65
	elif _action == "attack" or _hurt_lock > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
	else:
		if is_on_floor() and _jump_pressed() and not _jump_was_pressed:
			velocity.y = jump_velocity
		velocity.x = direction * (run_speed if _run_pressed() else walk_speed)
	_jump_was_pressed = _jump_pressed()
	if _action_time <= 0.0 and _action != "":
		_end_action()
	if _action == "" and _hurt_lock <= 0.0:
		if Input.is_physical_key_pressed(KEY_J) or Input.is_physical_key_pressed(KEY_Z):
			_start_action("attack", 0.38, "attack")
			_play_sfx(sfx_attack)
		elif Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			if is_on_floor():
				_start_action("slide", 0.42, "slide")
		elif Input.is_physical_key_pressed(KEY_X):
			_start_action("throw", 0.42, "throw")
			_throw_rock()
	_update_animation(direction)
	move_and_slide()
	global_position.x = clampf(global_position.x, 80.0, 1072.0)


func take_damage(amount: int = 1) -> void:
	if _dead or _invulnerability > 0.0:
		return
	health = maxi(0, health - amount)
	_play_sfx(sfx_hurt)
	_update_hud()
	_invulnerability = 0.75
	_action = ""
	_action_time = 0.0
	body_shape.scale.y = 1.0
	_attack_area.monitoring = false
	if health <= 0:
		_die()
	else:
		_hurt_lock = 0.45
		sprite.play("hurt")


func _die() -> void:
	_dead = true
	velocity = Vector2.ZERO
	_attack_area.monitoring = false
	sprite.play("death")
	var timer := get_tree().create_timer(1.5)
	timer.timeout.connect(_show_game_over)


func _start_action(action: String, duration: float, animation: String) -> void:
	_action = action
	_action_time = duration
	sprite.play(animation)


func _throw_rock() -> void:
	var projectile := ROCK_PROJECTILE.instantiate() as Area2D
	var level := get_tree().current_scene
	level.add_child(projectile)
	projectile.global_position = global_position + Vector2(_facing * 72.0, -18.0)
	projectile.call("configure", _facing, _selected_character_id)
	_play_sfx(sfx_throw)


func _play_sfx(sfx: AudioStreamPlayer) -> void:
	if sfx.stream != null:
		sfx.play()


func _end_action() -> void:
	if _action == "slide":
		body_shape.scale.y = 1.0
	_action = ""
	_attack_area.monitoring = false


func _build_attack_area() -> void:
	_attack_area = Area2D.new()
	_attack_area.name = "AttackHitbox"
	_attack_area.collision_layer = 0
	_attack_area.collision_mask = 1
	_attack_area.monitoring = false
	add_child(_attack_area)
	_attack_shape = CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(18.0, 16.0)
	_attack_shape.shape = box
	_attack_area.add_child(_attack_shape)
	_attack_area.body_entered.connect(_on_attack_body_entered)


func _on_attack_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.take_damage(10)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PlayerHUD"
	add_child(layer)
	var margin := MarginContainer.new()
	margin.name = "HUDContainer"
	margin.position = Vector2(12, 12)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 0)
	layer.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	margin.add_child(content)
	var label := Label.new()
	label.text = GameManager.CHARACTER_NAMES.get(_selected_character_id, "Pinky Monster").to_upper()
	label.add_theme_font_size_override("font_size", 14)
	content.add_child(label)
	_health_bar = ProgressBar.new()
	_health_bar.custom_minimum_size = Vector2(168, 16)
	_health_bar.size = Vector2(168, 16)
	_health_bar.show_percentage = false
	var bar_background := StyleBoxFlat.new()
	bar_background.bg_color = Color("202631")
	bar_background.set_corner_radius_all(3)
	_health_bar.add_theme_stylebox_override("background", bar_background)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("48d16c")
	bar_fill.set_corner_radius_all(3)
	_health_bar.add_theme_stylebox_override("fill", bar_fill)
	content.add_child(_health_bar)
	var controls := Label.new()
	controls.text = "A/D mover  Shift correr  Space saltar  J atacar  S deslizar  X lanzar"
	controls.visible = false
	content.add_child(controls)
	_game_over_layer = layer


func _update_hud() -> void:
	if is_instance_valid(_health_bar):
		_health_bar.max_value = max_health
		_health_bar.value = health


func _show_game_over() -> void:
	var panel := PanelContainer.new()
	panel.name = "GameOverPanel"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-170, -85)
	panel.custom_minimum_size = Vector2(340, 170)
	_game_over_layer.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	panel.add_child(content)
	var title := Label.new()
	title.text = "GAME OVER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var retry := Button.new()
	retry.text = "Reintentar"
	retry.pressed.connect(func(): get_tree().reload_current_scene())
	content.add_child(retry)
	retry.grab_focus()


func _build_frames(character_folder: String, prefix: String) -> void:
	var folder := "res://Assets/Sprites-primerprueba/" + character_folder + "/"
	var definitions := {
		"idle": ["Idle_4", 4, 8.0, true], "walk": ["Walk_6", 6, 10.0, true],
		"run": ["Run_6", 6, 12.0, true], "jump": ["Jump_8", 8, 12.0, false],
		"hurt": ["Hurt_4", 4, 12.0, false], "death": ["Death_8", 8, 10.0, false],
		"attack": ["Attack1_4", 4, 12.0, false], "attack2": ["Attack2_6", 6, 12.0, false],
		"walk_attack": ["Walk+Attack_6", 6, 10.0, true], "throw": ["Throw_4", 4, 10.0, false],
		"climb": ["Climb_4", 4, 10.0, true], "push": ["Push_6", 6, 10.0, true],
		"slide": ["Push_6", 6, 12.0, false]
	}
	var frames := SpriteFrames.new()
	for animation in definitions:
		var data: Array = definitions[animation]
		var texture := load(folder + prefix + "_" + data[0] + ".png") as Texture2D
		frames.add_animation(animation)
		frames.set_animation_speed(animation, data[2])
		frames.set_animation_loop(animation, data[3])
		for index in range(data[1]):
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(index * 32, 0, 32, 32)
			frames.add_frame(animation, atlas)
	sprite.sprite_frames = frames


func _horizontal_input() -> float:
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	return (1.0 if right else 0.0) - (1.0 if left else 0.0)


func _jump_pressed() -> bool:
	return Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_SPACE)


func _run_pressed() -> bool:
	return Input.is_physical_key_pressed(KEY_SHIFT)


func _update_animation(direction: float) -> void:
	if _dead or _hurt_lock > 0.0 or _action != "":
		return
	var next_animation := "jump" if not is_on_floor() else "idle"
	if is_on_floor() and direction != 0.0:
		next_animation = "run" if _run_pressed() else "walk"
	if sprite.animation != next_animation:
		sprite.play(next_animation)
