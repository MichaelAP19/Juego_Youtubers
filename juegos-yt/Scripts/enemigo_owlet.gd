extends CharacterBody2D

@export var max_health: int = 150
@export var move_speed: float = 95.0
@export var gravity: float = 980.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var sfx_hurt: AudioStreamPlayer = $SfxHurt

var health: int
var target: CharacterBody2D
var _facing := 1.0
var _attack_time := 0.0
var _hurt_time := 0.0
var _attack_area: Area2D
var _health_bar: ProgressBar
var _dead := false
var _victory_reported := false


func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	_build_frames()
	_build_sensors()
	_build_health_bar()
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_attack_time = maxf(0.0, _attack_time - delta)
	_hurt_time = maxf(0.0, _hurt_time - delta)
	if not is_on_floor():
		velocity.y += gravity * delta
	if not is_instance_valid(target) or not target.is_inside_tree() or target.get("_dead"):
		target = null
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
		_attack_area.monitoring = false
		_play("idle")
	else:
		var distance := target.global_position.x - global_position.x
		_facing = signf(distance) if not is_zero_approx(distance) else _facing
		sprite.flip_h = _facing < 0.0
		_attack_area.position.x = 13.0 * _facing
		if _hurt_time > 0.0:
			velocity.x = 0.0
			_play("hurt")
		elif absf(distance) > 95.0:
			velocity.x = signf(distance) * move_speed
			_play("walk")
		elif _attack_time <= 0.0:
			velocity.x = 0.0
			_attack_time = 0.75
			_play("attack")
			_attack_area.monitoring = true
		else:
			velocity.x = 0.0
			_attack_area.monitoring = _attack_time > 0.48
			if _attack_time <= 0.48:
				_play("idle")
	move_and_slide()


func take_damage(amount: int = 1) -> void:
	if _dead:
		return
	health = maxi(0, health - amount)
	_health_bar.value = health
	_play_sfx(sfx_hurt)
	if health <= 0:
		_dead = true
		velocity = Vector2.ZERO
		_attack_area.monitoring = false
		_play("death")
		_health_bar.hide()
		set_collision_layer_value(1, false)
		set_collision_mask_value(1, false)
	else:
		_hurt_time = 0.35
		_attack_area.monitoring = false
		_play("hurt")


func _on_animation_finished() -> void:
	if _dead and not _victory_reported and sprite.animation == "death":
		_victory_reported = true
		var level := get_tree().current_scene
		if level and level.has_method("show_victory"):
			level.show_victory()


func _play_sfx(sfx: AudioStreamPlayer) -> void:
	if sfx.stream != null:
		sfx.play()


func _build_sensors() -> void:
	var vision := Area2D.new()
	vision.name = "VisionArea"
	vision.collision_layer = 0
	vision.collision_mask = 1
	add_child(vision)
	var vision_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 92.0
	vision_shape.shape = circle
	vision.add_child(vision_shape)
	vision.body_entered.connect(_on_vision_body_entered)
	vision.body_exited.connect(_on_vision_body_exited)
	_attack_area = Area2D.new()
	_attack_area.name = "AttackHitbox"
	_attack_area.collision_layer = 0
	_attack_area.collision_mask = 1
	_attack_area.monitoring = false
	add_child(_attack_area)
	var hit_shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(18, 16)
	hit_shape.shape = box
	_attack_area.add_child(hit_shape)
	_attack_area.body_entered.connect(_on_attack_body_entered)


func _on_vision_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		target = body as CharacterBody2D


func _on_vision_body_exited(body: Node2D) -> void:
	if body == target:
		target = null


func _on_attack_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(1)


func _build_health_bar() -> void:
	_health_bar = ProgressBar.new()
	_health_bar.name = "HealthBar"
	_health_bar.position = Vector2(-4, -16)
	_health_bar.size = Vector2(40, 5)
	_health_bar.scale = Vector2(0.2, 0.2)
	_health_bar.max_value = max_health
	_health_bar.value = health
	_health_bar.show_percentage = false
	var bar_background := StyleBoxFlat.new()
	bar_background.bg_color = Color("202631")
	bar_background.set_corner_radius_all(1)
	_health_bar.add_theme_stylebox_override("background", bar_background)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("e65353")
	bar_fill.set_corner_radius_all(1)
	_health_bar.add_theme_stylebox_override("fill", bar_fill)
	add_child(_health_bar)


func _play(animation: String) -> void:
	if sprite.animation != animation:
		sprite.play(animation)


func _build_frames() -> void:
	var folder := "res://Assets/Sprites-primerprueba/2 Owlet_Monster/"
	var definitions := {
		"idle": ["Idle_4", 4, 8.0, true], "walk": ["Walk_6", 6, 10.0, true],
		"run": ["Run_6", 6, 12.0, true], "jump": ["Jump_8", 8, 12.0, false],
		"hurt": ["Hurt_4", 4, 12.0, false], "death": ["Death_8", 8, 10.0, false],
		"attack": ["Attack1_4", 4, 12.0, false], "attack2": ["Attack2_6", 6, 12.0, false],
		"walk_attack": ["Walk+Attack_6", 6, 10.0, true], "throw": ["Throw_4", 4, 10.0, false],
		"climb": ["Climb_4", 4, 10.0, true], "push": ["Push_6", 6, 10.0, true]
	}
	var frames := SpriteFrames.new()
	for animation in definitions:
		var data: Array = definitions[animation]
		var texture := load(folder + "Owlet_Monster_" + data[0] + ".png") as Texture2D
		frames.add_animation(animation)
		frames.set_animation_speed(animation, data[2])
		frames.set_animation_loop(animation, data[3])
		for index in range(data[1]):
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(index * 32, 0, 32, 32)
			frames.add_frame(animation, atlas)
	sprite.sprite_frames = frames
