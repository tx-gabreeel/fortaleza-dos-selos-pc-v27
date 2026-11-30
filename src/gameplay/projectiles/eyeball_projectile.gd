extends Area2D
class_name EyeballProjectile
## Projétil do Fantasma Ciclope: deslocamento linear e colisão sem efeitos de tela.

@export var speed: float = 270.0
@export var lifetime: float = 2.6
@export var damage: int = 1

var direction: Vector2 = Vector2.DOWN
var _age: float = 0.0


func setup(dir: Vector2, proj_speed: float = 270.0) -> void:
	direction = dir.normalized()
	speed = proj_speed


func _ready() -> void:
	add_to_group("enemy_projectiles")
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("receive_hit"):
			body.receive_hit(damage, global_position)
		queue_free()
	elif body.is_in_group("player_arrows"):
		if not body.get("is_charged"):
			body.queue_free()
		queue_free()
	elif not body.is_in_group("enemies"):
		queue_free()
