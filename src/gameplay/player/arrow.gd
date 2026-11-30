extends CharacterBody2D
class_name RunicArrow

@export var base_speed: float = 520.0
@export var lifetime: float = 2.2

var direction: Vector2 = Vector2.RIGHT
var arrow_type: int = GameState.ArrowType.MADEIRA
var is_charged: bool = false
var damage: float = 1.0
var bounces_left: int = 0
var pierce_left: int = 0
var _hit_targets: Array[int] = []


func _ready() -> void:
	add_to_group("player_arrows")


func setup(dir: Vector2, type: int, charged: bool, bonus_damage: float = 0.0, damage_scale: float = 1.0, extra_pierce: int = 0) -> void:
	direction = dir.normalized()
	arrow_type = type
	is_charged = charged
	rotation = direction.angle()

	damage = ((2.2 if is_charged else 1.0) + bonus_damage) * damage_scale
	pierce_left = extra_pierce
	var speed: float = base_speed * (1.35 if is_charged else 1.0)
	velocity = direction * speed

	if arrow_type == GameState.ArrowType.CRISTAL:
		bounces_left = 3
		modulate = Color(0.45, 0.92, 1.0)
	elif arrow_type == GameState.ArrowType.IGNEA:
		damage += 0.4 * damage_scale
		modulate = Color(1.0, 0.52, 0.2)
	elif is_charged:
		modulate = Color(0.85, 0.55, 1.0)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return

	var collision: KinematicCollision2D = move_and_collide(velocity * delta)
	if collision:
		_handle_collision(collision.get_collider(), collision.get_normal())


func _handle_collision(collider: Object, normal: Vector2) -> void:
	if collider == null:
		queue_free()
		return

	if collider.is_in_group("enemies") or collider.is_in_group("destructibles"):
		var id: int = collider.get_instance_id()
		if id not in _hit_targets:
			_hit_targets.append(id)
			if collider.has_method("receive_arrow_hit"):
				collider.receive_arrow_hit(damage, arrow_type, is_charged, direction)
		if not is_charged:
			if pierce_left > 0:
				pierce_left -= 1
			else:
				queue_free()
		return

	if bounces_left > 0:
		bounces_left -= 1
		direction = direction.bounce(normal).normalized()
		velocity = direction * velocity.length()
		rotation = direction.angle()
	else:
		queue_free()
