class_name PlayerBlessingComponent
extends Node

signal blessing_applied(blessing: Dictionary)
signal stats_updated

var extra_arrows: int = 0
var multishot_damage_scale: float = 1.0
var bow_draw_speed_mult: float = 1.0
var dash_cooldown_mult: float = 1.0
var arrow_pierce_count: int = 0
var active_blessings: Array[Dictionary] = []


func reset() -> void:
	extra_arrows = 0
	multishot_damage_scale = 1.0
	bow_draw_speed_mult = 1.0
	dash_cooldown_mult = 1.0
	arrow_pierce_count = 0
	active_blessings.clear()
	EventBus.blessings_changed.emit(active_blessings)


func apply_blessing(blessing: Dictionary, player: Node) -> void:
	active_blessings.append(blessing)
	var stat: String = str(blessing.get("stat", ""))
	var value: float = float(blessing.get("value", 0.0))

	match stat:
		"multishot":
			extra_arrows += int(value)
			multishot_damage_scale = 0.75 if extra_arrows == 1 else 0.65
		"draw_speed":
			bow_draw_speed_mult += value
			GameState.charge_speed_mult += value
			if "fire_cooldown" in player:
				player.fire_cooldown = maxf(0.10, player.fire_cooldown * 0.88)
		"dash_cd_mult":
			dash_cooldown_mult *= value
			GameState.move_speed_mult += 0.08
			if "dash_cooldown" in player:
				player.dash_cooldown = maxf(0.22, player.dash_cooldown * value)
		"max_hp":
			GameState.max_hearts += int(value)
			GameState.heal(2)
		"pierce":
			arrow_pierce_count += int(value)
			GameState.bow_damage_bonus += 0.25
		"mana_flow":
			GameState.max_mana += value
			GameState.mana = GameState.max_mana
			GameState.mana_regen_rate += 5.0
			EventBus.player_stats_changed.emit()

	EventBus.blessings_changed.emit(active_blessings)
	blessing_applied.emit(blessing)
	stats_updated.emit()


func get_shot_angles(base_dir: Vector2, spread_deg: float = 10.0) -> Array[Vector2]:
	var total: int = 1 + extra_arrows
	var dirs: Array[Vector2] = []
	if total <= 1:
		dirs.append(base_dir.normalized())
		return dirs
	var start_angle: float = -spread_deg * 0.5 * float(total - 1)
	for i in range(total):
		var angle_rad: float = deg_to_rad(start_angle + spread_deg * float(i))
		dirs.append(base_dir.normalized().rotated(angle_rad))
	return dirs
