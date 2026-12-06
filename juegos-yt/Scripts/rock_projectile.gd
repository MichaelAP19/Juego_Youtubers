extends Area2D

@export var speed: float = 520.0
@export var damage: int = 25

var direction: float = 1.0

@onready var rock_sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func configure(facing: float, character_id: String) -> void:
	direction = signf(facing) if not is_zero_approx(facing) else 1.0
	var folder := "1 Pink_Monster" if character_id == "pink_monster" else "3 Dude_Monster"
	var texture_name := "Rock1.png" if character_id == "pink_monster" else "Rock2.png"
	var texture := load("res://Assets/Sprites-primerprueba/%s/%s" % [folder, texture_name]) as Texture2D
	if is_instance_valid(rock_sprite):
		rock_sprite.texture = texture
		var rock_scale := 3.0 if character_id == "pink_monster" else 1.5
		rock_sprite.scale = Vector2(rock_scale, rock_scale)


func _physics_process(delta: float) -> void:
	global_position.x += direction * speed * delta
	rotation += delta * 12.0
	if global_position.x < -32.0 or global_position.x > 1184.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.take_damage(damage)
		set_deferred("monitoring", false)
		queue_free()
