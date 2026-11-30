extends CharacterBody2D
class_name GhostCyclops
## Fantasma Ciclope expandido com animações polidas em 8 direções (N, NE, E, SE, S, SW, W, NW):
## - Mantém distância de combate à distância e recua se Kael avançar.
## - Mantém a posição visual estável para reduzir movimento desnecessário na tela.
## - Sequência de ataque polida: prepara as garras -> arranca o próprio olho -> lança o globo
##   ocular em direção a Kael (órbita vazia) -> regenera o olho com brilho arcano.

@export var max_hp: float = 3.0
@export var move_speed: float = 78.0
@export var preferred_range: float = 245.0
@export var min_safe_range: float = 165.0
@export var max_attack_range: float = 410.0

@export var windup_duration: float = 0.28
@export var pluck_duration: float = 0.30
@export var empty_socket_duration: float = 0.95
@export var regen_duration: float = 0.90
@export var eyeball_projectile_scene: PackedScene

enum EyeState { INTACT, WINDUP, PLUCKING, SOCKET_EMPTY, REGENERATING }

const DIRS_8: Array[String] = [
	"east", "south_east", "south", "south_west",
	"west", "north_west", "north", "north_east"
]

var hp: float = 3.0
var facing_dir_name: String = "south"
var _eye_state: EyeState = EyeState.INTACT
var _state_timer: float = 0.0
var _attack_cooldown: float = 1.15
var _knockback_vel: Vector2 = Vector2.ZERO
var _burn_timer: float = 0.0
var _paused: bool = false
var _strafe_sign: float = 1.0

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
	add_to_group("enemies")
	hp = max_hp
	_strafe_sign = -1.0 if randf() < 0.5 else 1.0
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	EventBus.question_requested.connect(func(_q, _r): _paused = true)
	EventBus.question_answered.connect(func(_ok, _q, _r): _paused = false)
	if anim_sprite and anim_sprite.sprite_frames:
		anim_sprite.position = Vector2(0.0, -14.0)
		anim_sprite.rotation = 0.0
		anim_sprite.modulate = Color.WHITE
		anim_sprite.play("idle_south")


func _dir_to_name(vec: Vector2) -> String:
	var deg: float = rad_to_deg(vec.angle())
	if deg < 0.0:
		deg += 360.0
	return DIRS_8[int(round(deg / 45.0)) % 8]


func _physics_process(delta: float) -> void:
	if _paused:
		return

	_update_status_tint(delta)

	var player_node := get_tree().get_first_node_in_group("player") as Node2D
	if not player_node:
		velocity = _knockback_vel
		_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 520.0 * delta)
		move_and_slide()
		return

	var to_player: Vector2 = player_node.global_position - global_position
	var dist: float = to_player.length()
	var dir_to_player: Vector2 = to_player.normalized() if dist > 0.01 else Vector2.DOWN

	_update_ranged_movement(delta, dist, dir_to_player)
	_update_facing_direction(dir_to_player)
	_update_eye_state_machine(delta, dist, dir_to_player)

	_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 520.0 * delta)
	move_and_slide()


func _update_facing_direction(dir_to_player: Vector2) -> void:
	var look_vec: Vector2 = dir_to_player
	if _eye_state == EyeState.INTACT and velocity.length() > 35.0:
		look_vec = (velocity.normalized() * 0.65 + dir_to_player * 0.35).normalized()
	facing_dir_name = _dir_to_name(look_vec)


func _update_status_tint(delta: float) -> void:
	# Queimadura continua causando dano, mas não pisca nem cria partículas.
	if _burn_timer > 0.0:
		_burn_timer = maxf(0.0, _burn_timer - delta)
		hp -= 0.85 * delta
	if anim_sprite:
		anim_sprite.modulate = Color.WHITE
	if hp <= 0.0:
		_die()


func _update_ranged_movement(delta: float, dist: float, dir_to_player: Vector2) -> void:
	var perp: Vector2 = Vector2(-dir_to_player.y, dir_to_player.x) * _strafe_sign
	var desired_vel: Vector2 = Vector2.ZERO

	var safe_dist: float = min_safe_range * (1.25 if _eye_state != EyeState.INTACT else 1.0)
	if dist < safe_dist:
		var retreat_urgency: float = clampf((safe_dist - dist) / 70.0, 0.85, 1.50)
		desired_vel = (-dir_to_player * 1.15 + perp * 0.45).normalized() * (move_speed * retreat_urgency)
	elif dist > preferred_range + 45.0 and _eye_state == EyeState.INTACT:
		desired_vel = (dir_to_player * 0.85 + perp * 0.55).normalized() * (move_speed * 0.9)
	else:
		var strafe_scale: float = 0.25 if (_eye_state == EyeState.WINDUP or _eye_state == EyeState.PLUCKING) else 0.85
		desired_vel = perp * (move_speed * strafe_scale)

	velocity = velocity.lerp(desired_vel, 8.5 * delta) + _knockback_vel


func _play_dir_anim(prefix: String, frame_override: int = -1) -> void:
	if not anim_sprite or not anim_sprite.sprite_frames:
		return
	var anim_name: String = prefix + "_" + facing_dir_name
	if not anim_sprite.sprite_frames.has_animation(anim_name):
		return
	if frame_override >= 0:
		if anim_sprite.animation != anim_name:
			anim_sprite.animation = anim_name
		anim_sprite.pause()
		anim_sprite.frame = frame_override
	else:
		if anim_sprite.animation != anim_name or not anim_sprite.is_playing():
			anim_sprite.play(anim_name)


func _update_eye_state_machine(delta: float, dist: float, dir_to_player: Vector2) -> void:
	match _eye_state:
		EyeState.INTACT:
			var move_anim: String = "walk" if velocity.length() > 14.0 else "idle"
			_play_dir_anim(move_anim, -1)
			anim_sprite.scale = Vector2(1.15, 1.15)
			_attack_cooldown -= delta
			if _attack_cooldown <= 0.0 and dist <= max_attack_range:
				_eye_state = EyeState.WINDUP
				_state_timer = windup_duration

		EyeState.WINDUP:
			var w_prog: float = clampf(1.0 - (_state_timer / maxf(0.01, windup_duration)), 0.0, 1.0)
			_play_dir_anim("attack", clampi(int(round(w_prog * 3.0)), 0, 3))
			_state_timer -= delta
			if _state_timer <= 0.0:
				_eye_state = EyeState.PLUCKING
				_state_timer = pluck_duration

		EyeState.PLUCKING:
			var p_prog: float = clampf(1.0 - (_state_timer / maxf(0.01, pluck_duration)), 0.0, 1.0)
			_play_dir_anim("attack", clampi(4 + int(round(p_prog * 3.0)), 4, 7))
			_state_timer -= delta
			if _state_timer <= 0.0:
				_throw_eyeball(dir_to_player)
				_eye_state = EyeState.SOCKET_EMPTY
				_state_timer = empty_socket_duration

		EyeState.SOCKET_EMPTY:
			var s_prog: float = clampf(1.0 - (_state_timer / maxf(0.01, empty_socket_duration)), 0.0, 1.0)
			var throw_frame: int = clampi(8 + int(floor(s_prog * 4.0)), 8, 10)
			_play_dir_anim("attack", throw_frame)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_eye_state = EyeState.REGENERATING
				_state_timer = regen_duration

		EyeState.REGENERATING:
			var r_prog: float = clampf(1.0 - (_state_timer / maxf(0.01, regen_duration)), 0.0, 1.0)
			_play_dir_anim("regen", clampi(int(floor(r_prog * 4.0)), 0, 3))
			_state_timer -= delta
			if _state_timer <= 0.0:
				_eye_state = EyeState.INTACT
				_attack_cooldown = randf_range(0.95, 1.45)
				if randf() < 0.55:
					_strafe_sign *= -1.0


func _throw_eyeball(dir_to_player: Vector2) -> void:
	if eyeball_projectile_scene == null:
		return
	var proj := eyeball_projectile_scene.instantiate()
	proj.global_position = global_position + Vector2(0, -14) + dir_to_player * 20.0
	if proj.has_method("setup"):
		proj.setup(dir_to_player, 265.0)
	get_tree().current_scene.add_child(proj)


func receive_arrow_hit(damage: float, arrow_type: int, _is_charged: bool, hit_dir: Vector2) -> void:
	hp -= damage
	_knockback_vel = hit_dir * 220.0
	if arrow_type == GameState.ArrowType.IGNEA:
		_burn_timer = 2.5
	if hp <= 0.0:
		_die()


func _die() -> void:
	var roll: float = randf()
	if roll < 0.25 and GameState.hearts < GameState.max_hearts:
		GameState.heal(1)
	else:
		GameState.add_coins(2)
	queue_free()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("receive_hit"):
		body.receive_hit(1, global_position)
