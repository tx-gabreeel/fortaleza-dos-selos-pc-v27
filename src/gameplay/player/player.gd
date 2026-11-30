extends CharacterBody2D
class_name Player
## Protagonista Kael para PC no Godot 4.3+:
## - Caminhada unificada nas 8 direções e dash sem efeitos visuais intrusivos.
## - Ataque com arco em 4 etapas nas 8 direções com giro automático para o cursor.
## - Componente de Bênçãos Roguelike (multishot, perfuração e melhorias do arco).

@export var base_speed: float = 200.0
@export var dash_speed: float = 470.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.60

@export var charge_threshold: float = 0.45
@export var max_charge_time: float = 1.15
@export var fire_cooldown: float = 0.22

@export var arrow_scene: PackedScene

const DIRS_8: Array[String] = [
	"east", "south_east", "south", "south_west",
	"west", "north_west", "north", "north_east"
]

enum BowStage { HOLSTERED, HOLD_BOW, NOCK_ARROW, DRAW_STRING, RELEASE }

var base_facing_vector: Vector2 = Vector2.DOWN
var base_facing_dir_name: String = "south"

var active_facing_vector: Vector2 = Vector2.DOWN
var facing_dir_name: String = "south"
var shoot_vector: Vector2 = Vector2.DOWN

var _is_charging: bool = false
var _charge_time: float = 0.0
var _fire_cd_timer: float = 0.0
var _dash_timer: float = 0.0
var _dash_cd_timer: float = 0.0
var _dash_vector: Vector2 = Vector2.ZERO
var _is_dashing: bool = false
var _invuln_timer: float = 0.0
var _controls_locked: bool = false

var _bow_stage: BowStage = BowStage.HOLSTERED
var _bow_stage_timer: float = 0.0
var _quick_release_queued: bool = false
var _attack_aim_locked_to_mouse: bool = false
var _locked_shot_dir: Vector2 = Vector2.DOWN

var _aim_indicator: Polygon2D
var blessings: PlayerBlessingComponent

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var action_sprite: Sprite2D = $ActionSprite2D
@onready var muzzle: Marker2D = $Muzzle


func _ready() -> void:
	add_to_group("player")
	blessings = get_node_or_null("BlessingComponent") as PlayerBlessingComponent
	if not blessings:
		blessings = PlayerBlessingComponent.new()
		blessings.name = "BlessingComponent"
		add_child(blessings)

	EventBus.question_requested.connect(func(_q, _r): _lock_controls(true))
	EventBus.question_answered.connect(func(_ok, _q, _r): _lock_controls(false))

	if action_sprite:
		action_sprite.visible = false
	if anim_sprite and anim_sprite.sprite_frames:
		anim_sprite.visible = true
		anim_sprite.play("idle_south")

	_setup_aim_indicator()


func apply_blessing(blessing: Dictionary) -> void:
	if blessings:
		blessings.apply_blessing(blessing, self)


func _setup_aim_indicator() -> void:
	_aim_indicator = Polygon2D.new()
	_aim_indicator.polygon = PackedVector2Array([
		Vector2(24, -3), Vector2(32, 0), Vector2(24, 3)
	])
	_aim_indicator.color = Color(0.99, 0.88, 0.32, 0.85)
	add_child(_aim_indicator)



func _unhandled_input(event: InputEvent) -> void:
	if _controls_locked or GameState.hearts <= 0 or GameState.run_finished:
		return

	if event.is_action_pressed("cycle_arrow"):
		GameState.cycle_arrow_type()
	elif event.is_action_pressed("arrow_wood"):
		GameState.set_arrow_type(GameState.ArrowType.MADEIRA)
	elif event.is_action_pressed("arrow_fire"):
		GameState.set_arrow_type(GameState.ArrowType.IGNEA)
	elif event.is_action_pressed("arrow_crystal"):
		GameState.set_arrow_type(GameState.ArrowType.CRISTAL)
	elif event.is_action_pressed("dash") and _dash_cd_timer <= 0.0 and not _is_dashing:
		var move_in := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		_dash_vector = move_in if move_in.length() > 0.1 else base_facing_vector
		_is_dashing = true
		_dash_timer = dash_duration
		_dash_cd_timer = dash_cooldown
		_invuln_timer = maxf(_invuln_timer, dash_duration + 0.08)


func _physics_process(delta: float) -> void:
	if _controls_locked or GameState.hearts <= 0 or GameState.run_finished:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if _fire_cd_timer > 0.0:
		_fire_cd_timer -= delta
	if _dash_cd_timer > 0.0:
		_dash_cd_timer -= delta
	if _invuln_timer > 0.0:
		_invuln_timer = maxf(0.0, _invuln_timer - delta)

	var move_input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_update_base_direction(move_input)

	if _is_dashing:
		_dash_timer -= delta
		velocity = _dash_vector * dash_speed
		move_and_slide()
		_update_active_facing()
		_update_character_visuals(_dash_vector, delta)
		if _dash_timer <= 0.0:
			_is_dashing = false
		return

	var speed_mult: float = 0.78 if _is_charging else 1.0
	velocity = move_input * base_speed * GameState.move_speed_mult * speed_mult
	move_and_slide()

	_update_bow_state(delta)
	_update_active_facing()
	_update_character_visuals(move_input, delta)


func _dir_to_name(vec: Vector2) -> String:
	var deg: float = rad_to_deg(vec.angle())
	if deg < 0.0:
		deg += 360.0
	return DIRS_8[int(round(deg / 45.0)) % 8]


func _update_base_direction(move_input: Vector2) -> void:
	var arrow_dir: Vector2 = Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if arrow_dir.length() > 0.1:
		base_facing_vector = arrow_dir.normalized()
	elif move_input.length() > 0.1:
		base_facing_vector = move_input.normalized()

	base_facing_dir_name = _dir_to_name(base_facing_vector)


func _get_mouse_direction() -> Vector2:
	var mouse_delta: Vector2 = get_global_mouse_position() - global_position
	if mouse_delta.length() > 2.0:
		return mouse_delta.normalized()
	return base_facing_vector


func _update_bow_state(delta: float) -> void:
	if Input.is_action_pressed("shoot") and _fire_cd_timer <= 0.0 and not _quick_release_queued:
		if not _is_charging:
			_is_charging = true
			_charge_time = 0.0
			_bow_stage = BowStage.HOLD_BOW
			_bow_stage_timer = 0.0
			_attack_aim_locked_to_mouse = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

		_charge_time = minf(max_charge_time, _charge_time + delta * GameState.charge_speed_mult)
		_bow_stage_timer += delta

		if _bow_stage_timer < 0.08:
			_bow_stage = BowStage.HOLD_BOW
		elif _bow_stage_timer < 0.17:
			_bow_stage = BowStage.NOCK_ARROW
		else:
			_bow_stage = BowStage.DRAW_STRING

		var current_aim: Vector2 = _get_mouse_direction() if _attack_aim_locked_to_mouse else base_facing_vector
		shoot_vector = current_aim
		_locked_shot_dir = current_aim

		var ratio: float = clampf(_charge_time / charge_threshold, 0.0, 1.0)
		EventBus.charge_progress_changed.emit(ratio)
		_aim_indicator.color = Color(0.99, 0.88, 0.32, 0.85)
		_aim_indicator.scale = Vector2.ONE

	elif _is_charging and Input.is_action_just_released("shoot"):
		var final_dir: Vector2 = _get_mouse_direction() if _attack_aim_locked_to_mouse else base_facing_vector
		shoot_vector = final_dir
		_locked_shot_dir = final_dir
		if _bow_stage_timer < 0.16:
			_quick_release_queued = true
		else:
			_execute_bow_release()

	elif _quick_release_queued:
		_bow_stage_timer += delta
		if _bow_stage_timer < 0.08:
			_bow_stage = BowStage.HOLD_BOW
		elif _bow_stage_timer < 0.16:
			_bow_stage = BowStage.NOCK_ARROW
		else:
			_bow_stage = BowStage.DRAW_STRING
			_quick_release_queued = false
			_execute_bow_release()

	elif _bow_stage == BowStage.RELEASE:
		_bow_stage_timer -= delta
		if _bow_stage_timer <= 0.0:
			_bow_stage = BowStage.HOLSTERED
			_attack_aim_locked_to_mouse = false
			active_facing_vector = base_facing_vector
			facing_dir_name = base_facing_dir_name


func _execute_bow_release() -> void:
	var is_piercing: bool = _charge_time >= charge_threshold
	_release_arrow(is_piercing, _locked_shot_dir)
	_is_charging = false
	_charge_time = 0.0
	_bow_stage = BowStage.RELEASE
	_bow_stage_timer = 0.16
	_aim_indicator.color = Color(0.99, 0.88, 0.32, 0.85)
	_aim_indicator.scale = Vector2.ONE
	EventBus.charge_progress_changed.emit(0.0)


func _update_active_facing() -> void:
	if _bow_stage != BowStage.HOLSTERED:
		if _is_charging and not _quick_release_queued:
			active_facing_vector = _get_mouse_direction() if _attack_aim_locked_to_mouse else base_facing_vector
		else:
			active_facing_vector = _locked_shot_dir
	else:
		active_facing_vector = base_facing_vector

	facing_dir_name = _dir_to_name(active_facing_vector)
	muzzle.position = active_facing_vector * 22.0
	_aim_indicator.rotation = active_facing_vector.angle()


func _update_character_visuals(move_input: Vector2, _delta: float) -> void:
	if action_sprite:
		action_sprite.visible = false
	if not anim_sprite or not anim_sprite.sprite_frames:
		return

	anim_sprite.visible = true
	var is_moving: bool = (move_input.length() > 0.1 or _is_dashing)

	if _bow_stage != BowStage.HOLSTERED:
		var bow_anim: String = "bow_" + facing_dir_name
		if anim_sprite.sprite_frames.has_animation(bow_anim):
			if anim_sprite.animation != bow_anim:
				anim_sprite.animation = bow_anim
			anim_sprite.pause()
			var target_frame: int = 0
			match _bow_stage:
				BowStage.HOLD_BOW:
					target_frame = clampi(int(round((_bow_stage_timer / 0.08) * 3.0)), 1, 3)
				BowStage.NOCK_ARROW:
					target_frame = clampi(4 + int(round(((_bow_stage_timer - 0.08) / 0.09) * 1.0)), 4, 5)
				BowStage.DRAW_STRING:
					var draw_ratio: float = clampf(_charge_time / charge_threshold, 0.0, 1.0)
					target_frame = clampi(6 + int(round(draw_ratio * 2.0)), 6, 8)
				BowStage.RELEASE:
					var rel_prog: float = clampf(1.0 - (_bow_stage_timer / 0.16), 0.0, 1.0)
					target_frame = clampi(9 + int(round(rel_prog * 3.0)), 9, 12)
			anim_sprite.frame = target_frame
		anim_sprite.position = Vector2(0, -18.0)
		anim_sprite.rotation = 0.0
		anim_sprite.scale = Vector2(1.25, 1.25)
		return

	if is_moving:
		var walk_anim: String = "walk_" + facing_dir_name
		if anim_sprite.sprite_frames.has_animation(walk_anim):
			if anim_sprite.animation != walk_anim or not anim_sprite.is_playing():
				anim_sprite.play(walk_anim)
		anim_sprite.position = Vector2(0, -18.0)
		anim_sprite.rotation = 0.0
		anim_sprite.scale = Vector2(1.25, 1.25)
		return

	var idle_anim: String = "idle_" + facing_dir_name
	if anim_sprite.sprite_frames.has_animation(idle_anim):
		if anim_sprite.animation != idle_anim:
			anim_sprite.play(idle_anim)
	anim_sprite.position = Vector2(0, -18.0)
	anim_sprite.rotation = 0.0
	anim_sprite.scale = Vector2(1.25, 1.25)


func _release_arrow(is_charged: bool, dir: Vector2) -> void:
	var arrow_type: int = GameState.current_arrow
	if arrow_type == GameState.ArrowType.IGNEA and not GameState.spend_mana(15.0):
		arrow_type = GameState.ArrowType.MADEIRA
	elif arrow_type == GameState.ArrowType.CRISTAL and not GameState.spend_mana(20.0):
		arrow_type = GameState.ArrowType.MADEIRA

	_fire_cd_timer = fire_cooldown
	if not arrow_scene:
		return

	var shot_dirs: Array[Vector2] = blessings.get_shot_angles(dir, 10.0) if blessings else [dir]
	var dmg_scale: float = blessings.multishot_damage_scale if blessings else 1.0
	var extra_pierce: int = blessings.arrow_pierce_count if blessings else 0

	for shot_dir in shot_dirs:
		var arrow_inst := arrow_scene.instantiate()
		arrow_inst.global_position = global_position + shot_dir * 22.0
		arrow_inst.setup(shot_dir, arrow_type, is_charged, GameState.bow_damage_bonus, dmg_scale, extra_pierce)
		get_tree().current_scene.add_child(arrow_inst)


func receive_hit(damage: int = 1, knockback_from: Vector2 = Vector2.ZERO) -> void:
	if _invuln_timer > 0.0 or GameState.hearts <= 0 or GameState.run_finished:
		return
	GameState.take_damage(damage)
	if GameState.run_finished:
		# O sinal game_over pode pausar a árvore imediatamente. Não tente aplicar
		# knockback nem chamar move_and_slide depois que a derrota foi disparada.
		_controls_locked = true
		_is_dashing = false
		velocity = Vector2.ZERO
		rotation = deg_to_rad(90.0)
		return
	_invuln_timer = 1.15
	if knockback_from != Vector2.ZERO:
		velocity = (global_position - knockback_from).normalized() * 290.0
		move_and_slide()
	if GameState.hearts <= 0:
		rotation = deg_to_rad(90.0)


func _lock_controls(locked: bool) -> void:
	_controls_locked = locked
	_is_charging = false
	_quick_release_queued = false
	_charge_time = 0.0
	_bow_stage = BowStage.HOLSTERED
	_attack_aim_locked_to_mouse = false
	active_facing_vector = base_facing_vector
	facing_dir_name = base_facing_dir_name
