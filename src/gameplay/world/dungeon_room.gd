extends Node2D
class_name DungeonRoom
## Controlador procedural de andares e salas da Fortaleza dos Selos (v22):
## - Portas geradas apenas quando existe uma sala conectada naquela direção.
## - wall_patch.tscn fecha visualmente as direções sem sala vizinha.
## - Teleporte entre salas preserva a posição de entrada oposta e mantém a câmera fixa no centro da sala.
## - Limites físicos alinhados ao fundo (Y=90..626) e entradas seguras nas portas.
## - Fundos ilustrados estáticos para os cinco andares, sem efeitos de tela.

@export var ghost_scene: PackedScene
@export var porta_scene: PackedScene = preload("res://src/scenes/Porta.tscn")
@export var wall_patch_scene: PackedScene = preload("res://src/scenes/wall_patch.tscn")

const DIR_DELTA: Dictionary = {
	"North": Vector2i(0, -1),
	"South": Vector2i(0, 1),
	"West": Vector2i(-1, 0),
	"East": Vector2i(1, 0),
}

const OPPOSITE_DIR: Dictionary = {
	"North": "South",
	"South": "North",
	"West": "East",
	"East": "West",
}

const ENTRY_SPAWN_POS: Dictionary = {
	"North": Vector2(480, 210),
	"South": Vector2(480, 510),
	"West": Vector2(115, 358),
	"East": Vector2(845, 358),
}

const DOOR_POSITIONS: Dictionary = {
	"North": Vector2(480, 132),
	"South": Vector2(480, 590),
	"West": Vector2(72, 358),
	"East": Vector2(888, 358),
}

const WALL_PATCH_POSITIONS: Dictionary = {
	"North": Vector2(480, 132),
	"South": Vector2(480, 590),
	"West": Vector2(72, 358),
	"East": Vector2(888, 358),
}

var _room_locked: bool = false
var _horde_active: bool = false
var _door_transition_cd: float = 0.0

var _floor_rooms: Dictionary = {}
var _current_coord: Vector2i = Vector2i.ZERO
var _stairs_coord: Vector2i = Vector2i(999, 999)
var _stairs_unlocked: bool = false
var _stairs_area: Area2D
var _stairs_visual: Polygon2D
var _stairs_label: Label

var _visual_floor: int = 1

@onready var room_bg: Sprite2D = $RoomBG
@onready var doors_container: Node2D = $DoorBarriers
@onready var generated_door_visuals: Node2D = $GeneratedDoorVisuals
@onready var spawn_circle: Marker2D = $CenterRuneCircle
@onready var rune_altar: CenterRuneAltar = $CenterRuneAltar
@onready var player: Player = $Player


func _ready() -> void:
	y_sort_enabled = true
	GameState.reset_run()
	MathEngine.start_new_campaign()
	GameState.start_campaign_timer()

	_setup_stairs_node()

	EventBus.horde_triggered.connect(_on_horde_triggered)
	EventBus.room_lock_changed.connect(_set_doors_locked)
	EventBus.question_answered.connect(_on_question_answered)
	EventBus.seal_progress_changed.connect(_on_seal_progress_changed)
	EventBus.floor_changed.connect(_on_floor_changed)

	for exit_area in $DoorExits.get_children():
		if exit_area is Area2D:
			exit_area.body_entered.connect(_on_door_exit_entered)

	_apply_floor_theme(MathEngine.current_floor)
	_build_floor_layout(MathEngine.current_floor)
	_enter_room(Vector2i.ZERO, Vector2(480, 445))
	_announce_floor_goal(MathEngine.current_floor)


func _unhandled_input(event: InputEvent) -> void:
	# Atalho de debug (F1 a F5) para alternar e inspecionar o cenário de cada andar
	if event is InputEventKey and event.pressed and not event.echo:
		var preview_floor := 0
		match event.keycode:
			KEY_F1: preview_floor = 1
			KEY_F2: preview_floor = 2
			KEY_F3: preview_floor = 3
			KEY_F4: preview_floor = 4
			KEY_F5: preview_floor = 5
		if preview_floor > 0:
			_apply_floor_theme(preview_floor)
			var theme_data := FloorThemeConfig.get_theme(preview_floor)
			EventBus.toast_requested.emit("Prévia Visual — Andar %d: %s" % [preview_floor, theme_data["name"]], theme_data["primary"])


func _apply_floor_theme(floor_num: int) -> void:
	_visual_floor = clampi(floor_num, 1, 5)
	var theme_data: Dictionary = FloorThemeConfig.get_theme(_visual_floor)
	var background_texture: Texture2D = FloorThemeConfig.get_background_texture(_visual_floor)

	# Fundo estático: sem vinheta, partículas, modulação global ou luz pulsante.
	if is_instance_valid(room_bg) and background_texture:
		room_bg.texture = background_texture
		room_bg.centered = false
		room_bg.position = Vector2(0.0, 90.0)
		room_bg.scale = Vector2(
			960.0 / float(background_texture.get_width()),
			536.0 / float(background_texture.get_height())
		)
		room_bg.self_modulate = Color.WHITE


	if is_instance_valid(_stairs_visual):
		var stair_color: Color = theme_data["primary"]
		_stairs_visual.color = Color(stair_color.r, stair_color.g, stair_color.b, 0.92)


func _announce_floor_goal(floor_num: int) -> void:
	var req: int = MathEngine.get_required_for_current_floor()
	if req == 1:
		EventBus.toast_requested.emit("Andar %d: Explore o mapa até encontrar a Sala do Selo!" % floor_num, Color(0.38, 0.85, 0.98))
	else:
		EventBus.toast_requested.emit("Andar %d: Encontre e purifique os %d Selos espalhados pelo mapa!" % [floor_num, req], Color(0.38, 0.85, 0.98))


func _setup_stairs_node() -> void:
	_stairs_area = Area2D.new()
	_stairs_area.name = "FloorStairs"
	_stairs_area.position = Vector2(480, 175)
	_stairs_area.collision_layer = 0
	_stairs_area.collision_mask = 2
	_stairs_area.visible = false
	_stairs_area.monitoring = false

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(76, 54)
	col.shape = shape
	_stairs_area.add_child(col)

	_stairs_visual = Polygon2D.new()
	_stairs_visual.polygon = PackedVector2Array([
		Vector2(-32, -22), Vector2(32, -22), Vector2(32, 22), Vector2(-32, 22)
	])
	_stairs_visual.color = Color(0.20, 0.88, 0.65, 0.92)
	_stairs_area.add_child(_stairs_visual)

	_stairs_label = Label.new()
	_stairs_label.text = "ESCADA ↑"
	_stairs_label.position = Vector2(-34, -38)
	_stairs_label.add_theme_color_override("font_color", Color(0.99, 0.94, 0.45))
	_stairs_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	_stairs_label.add_theme_constant_override("outline_size", 4)
	_stairs_area.add_child(_stairs_label)

	_stairs_area.body_entered.connect(_on_stairs_entered)
	add_child(_stairs_area)


func _build_floor_layout(floor_num: int) -> void:
	_floor_rooms.clear()
	_stairs_unlocked = false
	_stairs_coord = Vector2i(999, 999)
	_update_stairs_visibility()

	var required_seals: int = MathEngine.get_required_for_current_floor()
	var target_rooms: int = clampi(3 + floor_num + required_seals, 5, 13)

	var rng := RandomNumberGenerator.new()
	rng.randomize()

	var coords: Array[Vector2i] = [Vector2i.ZERO]
	var coord_set: Dictionary = {Vector2i.ZERO: true}
	var parent_map: Dictionary = {Vector2i.ZERO: Vector2i.ZERO}
	var depth_map: Dictionary = {Vector2i.ZERO: 0}
	var edges: Dictionary = {Vector2i.ZERO: {}}

	var dirs: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)
	]

	var safety: int = 0
	while coords.size() < target_rooms and safety < 400:
		safety += 1
		var base_idx: int = rng.randi_range(maxi(0, coords.size() - 4), coords.size() - 1)
		var base_c: Vector2i = coords[base_idx]
		var d: Vector2i = dirs[rng.randi_range(0, dirs.size() - 1)]
		var cand: Vector2i = base_c + d

		if abs(cand.x) > 3 or abs(cand.y) > 2:
			continue
		if coord_set.has(cand):
			continue
		if _would_form_dense_quad(cand, coord_set):
			continue

		coord_set[cand] = true
		coords.append(cand)
		parent_map[cand] = base_c
		depth_map[cand] = int(depth_map[base_c]) + 1
		edges[cand] = {}

		# Toda sala ortogonalmente adjacente representa uma passagem real.
		# Isso mantém doors, Porta.tscn, DoorExits e colisões sincronizados.
		for direction_delta in dirs:
			var adjacent_coord: Vector2i = cand + direction_delta
			if coord_set.has(adjacent_coord):
				_connect_rooms(edges, cand, adjacent_coord)

	var candidates: Array[Vector2i] = []
	for c in coords:
		if c != Vector2i.ZERO:
			candidates.append(c)

	candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var deg_a: int = edges[a].size()
		var deg_b: int = edges[b].size()
		var leaf_a: int = 1 if deg_a == 1 else 0
		var leaf_b: int = 1 if deg_b == 1 else 0
		if leaf_a != leaf_b:
			return leaf_a > leaf_b
		var dist_a: int = int(depth_map[a]) * 10 + abs(a.x) + abs(a.y)
		var dist_b: int = int(depth_map[b]) * 10 + abs(b.x) + abs(b.y)
		return dist_a > dist_b
	)

	var seal_set: Dictionary = {}
	for i in range(mini(required_seals, candidates.size())):
		seal_set[candidates[i]] = true

	for c in coords:
		var doors: Dictionary = {}
		for d_name in DIR_DELTA.keys():
			var nb: Vector2i = c + DIR_DELTA[d_name]
			if edges[c].has(nb):
				doors[d_name] = nb

		var is_seal: bool = seal_set.has(c)
		var r_type: String = "normal"
		if c == Vector2i.ZERO:
			r_type = "start"
		elif is_seal:
			r_type = "seal"

		var enemy_count: int = 0
		if r_type != "start":
			var d_val: int = int(depth_map[c])
			enemy_count = clampi(2 + int(floor_num >= 3) + int(is_seal) + int(d_val >= 3 and floor_num >= 4), 2, 4)


		_floor_rooms[c] = {
			"coord": c,
			"room_id": "floor_%d_room_%d_%d" % [floor_num, c.x, c.y],
			"type": r_type,
			"has_seal": is_seal,
			"seal_solved": false,
			"visited": false,
			"discovered": (c == Vector2i.ZERO),
			"cleared": (c == Vector2i.ZERO),
			"enemy_count": enemy_count,
			"doors": doors,
		}

	for neighbor in _floor_rooms[Vector2i.ZERO]["doors"].values():
		if _floor_rooms.has(neighbor):
			_floor_rooms[neighbor]["discovered"] = true


func _connect_rooms(edges: Dictionary, a: Vector2i, b: Vector2i) -> void:
	edges[a][b] = true
	edges[b][a] = true


func _would_form_dense_quad(cand: Vector2i, coord_set: Dictionary) -> bool:
	var offsets: Array[Vector2i] = [
		Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)
	]
	for off in offsets:
		var p1 := cand + Vector2i(off.x, 0)
		var p2 := cand + Vector2i(0, off.y)
		var p3 := cand + off
		if coord_set.has(p1) and coord_set.has(p2) and coord_set.has(p3):
			return true
	return false


func _clear_transient_entities() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()

	for child in get_children():
		if child is Area2D and child.name != "FloorStairs" and child.name != "CenterRuneAltar" and child.get_parent() == self:
			if child.scene_file_path != "":
				child.queue_free()


func _enter_room(coord: Vector2i, spawn_pos: Vector2) -> void:
	_clear_transient_entities()
	_horde_active = false
	_door_transition_cd = 0.25

	_current_coord = coord
	var room: Dictionary = _floor_rooms[coord]
	room["visited"] = true
	room["discovered"] = true

	for neighbor in room["doors"].values():
		if _floor_rooms.has(neighbor):
			_floor_rooms[neighbor]["discovered"] = true

	player.global_position = spawn_pos

	var has_seal: bool = room.get("has_seal", false)
	if rune_altar:
		rune_altar.visible = has_seal
		rune_altar.set_deferred("monitoring", has_seal)
		if has_seal:
			rune_altar.configure_for_room(room["room_id"], room.get("seal_solved", false))

	_update_stairs_visibility()
	configurar_portas_da_sala(room)

	if not room["cleared"] and room["type"] != "start":
		var count: int = int(room.get("enemy_count", 2))
		_spawn_room_ghosts(count)
	else:
		_set_doors_locked(false)

	_emit_map_update()


func configurar_portas_da_sala(room: Dictionary) -> void:
	# Recria apenas os elementos visuais da sala atual; as barreiras físicas
	# existentes continuam sendo controladas por _refresh_doors_visuals().
	for child in generated_door_visuals.get_children():
		generated_door_visuals.remove_child(child)
		child.queue_free()

	var room_coord: Vector2i = room.get("coord", _current_coord)
	var theme_data: Dictionary = FloorThemeConfig.get_theme(_visual_floor)

	for direction in ["North", "South", "East", "West"]:
		var neighbor_coord: Vector2i = room_coord + DIR_DELTA[direction]
		var neighbor_exists: bool = _floor_rooms.has(neighbor_coord)
		var has_opening: bool = neighbor_exists

		if has_opening:
			if porta_scene:
				var door_instance := porta_scene.instantiate() as Node2D
				if door_instance:
					door_instance.name = direction + "Door"
					door_instance.position = DOOR_POSITIONS[direction]
					if door_instance.has_method("configurar"):
						door_instance.call("configurar", direction, theme_data)
					generated_door_visuals.add_child(door_instance)
		else:
			if wall_patch_scene:
				var wall_instance := wall_patch_scene.instantiate() as Node2D
				if wall_instance:
					wall_instance.name = direction + "WallPatch"
					wall_instance.position = WALL_PATCH_POSITIONS[direction]
					if wall_instance.has_method("configurar"):
						wall_instance.call("configurar", direction, theme_data)
					generated_door_visuals.add_child(wall_instance)

	_refresh_doors_visuals(room)



func _refresh_doors_visuals(room: Dictionary) -> void:
	var room_coord: Vector2i = room.get("coord", _current_coord)
	for direction in ["North", "South", "East", "West"]:
		var neighbor_coord: Vector2i = room_coord + DIR_DELTA[direction]
		var neighbor_exists: bool = _floor_rooms.has(neighbor_coord)
		var has_door: bool = neighbor_exists

		var barrier := doors_container.get_node_or_null(direction + "Barrier") as Node2D
		var exit_area := $DoorExits.get_node_or_null(direction + "Exit") as Area2D
		if exit_area:
			exit_area.monitoring = has_door
			var exit_collision := exit_area.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if exit_collision:
				exit_collision.set_deferred("disabled", not has_door)

		if barrier:
			barrier.visible = not has_door or _room_locked
			var visual := barrier.get_node_or_null("Visual") as ColorRect
			if visual:
				visual.visible = has_door and _room_locked
				visual.material = null
				visual.color = Color(0.18, 0.24, 0.36, 0.92)
			var barrier_collision := barrier.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if barrier_collision:
				barrier_collision.set_deferred("disabled", has_door and not _room_locked)


func _spawn_room_ghosts(count: int) -> void:
	if not ghost_scene:
		return
	_horde_active = true
	_set_doors_locked(true)
	var offsets: Array[Vector2] = [
		Vector2(-150, -90), Vector2(150, -90), Vector2(-140, 110), Vector2(140, 110)
	]
	for i in range(mini(count, offsets.size())):
		var ghost := ghost_scene.instantiate()
		ghost.global_position = spawn_circle.global_position + offsets[i]
		add_child(ghost)


func _process(delta: float) -> void:
	if _door_transition_cd > 0.0:
		_door_transition_cd = maxf(0.0, _door_transition_cd - delta)

	if _horde_active:
		var remaining: int = get_tree().get_nodes_in_group("enemies").size()
		if remaining == 0:
			_horde_active = false
			var room: Dictionary = _floor_rooms[_current_coord]
			room["cleared"] = true
			_set_doors_locked(false)
			_refresh_doors_visuals(room)
			EventBus.horde_cleared.emit()
			if room.get("has_seal", false) and not room.get("seal_solved", false):
				EventBus.toast_requested.emit("Sala do Selo limpa! Pise no Círculo Rúnico e aperte [E]!", Color(0.99, 0.88, 0.28))
			else:
				EventBus.toast_requested.emit("Sala limpa! As portas estão abertas.", Color(0.35, 0.95, 0.6))


func _set_doors_locked(locked: bool) -> void:
	_room_locked = locked
	if _floor_rooms.has(_current_coord):
		_refresh_doors_visuals(_floor_rooms[_current_coord])


func _on_horde_triggered(_diff_score: float, enemy_count: int) -> void:
	_horde_active = true
	_set_doors_locked(true)
	EventBus.toast_requested.emit("Resposta incorreta! %d fantasmas surgiram!" % enemy_count, Color(0.85, 0.35, 0.98))
	if not ghost_scene:
		return
	for i in range(enemy_count):
		var ghost := ghost_scene.instantiate()
		var angle: float = (TAU / float(enemy_count)) * float(i)
		var radius: float = 145.0
		ghost.global_position = spawn_circle.global_position + Vector2.from_angle(angle) * radius
		add_child(ghost)


func _on_question_answered(correct: bool, _q_data: Dictionary, answered_room_id: String) -> void:
	if not correct:
		return
	for c in _floor_rooms.keys():
		if _floor_rooms[c].get("room_id", "") == answered_room_id:
			_floor_rooms[c]["seal_solved"] = true
			break
	_emit_map_update()


func _on_seal_progress_changed(floor_solved: int, floor_required: int, _total: int) -> void:
	if floor_solved >= floor_required and not _stairs_unlocked:
		_stairs_unlocked = true
		_stairs_coord = _current_coord
		_update_stairs_visibility()
		_emit_map_update()
		EventBus.toast_requested.emit("Último Selo purificado! A Escada para o próximo andar abriu nesta sala!", Color(0.25, 0.96, 0.72))
	elif floor_solved < floor_required:
		var rem: int = floor_required - floor_solved
		EventBus.toast_requested.emit("Selo purificado! Explore o mapa para achar os outros %d selo(s)." % rem, Color(0.38, 0.88, 0.98))


func _update_stairs_visibility() -> void:
	if not _stairs_area:
		return
	var on_stairs_room: bool = (_current_coord == _stairs_coord)
	var can_show: bool = on_stairs_room and _stairs_unlocked
	_stairs_area.visible = can_show
	_stairs_area.set_deferred("monitoring", can_show)


func _on_stairs_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or not _stairs_unlocked:
		return
	if MathEngine.advance_to_next_floor():
		if not MathEngine.campaign_completed:
			_apply_floor_theme(MathEngine.current_floor)
			_build_floor_layout(MathEngine.current_floor)
			_enter_room(Vector2i.ZERO, Vector2(480, 445))
			var meta: Dictionary = MathEngine.get_current_floor_meta()
			var req: int = MathEngine.get_required_for_current_floor()
			EventBus.toast_requested.emit("Andar %d: %s — Encontre %d Selo(s)!" % [meta["floor"], meta["name"], req], Color(0.38, 0.88, 0.98))


func _on_door_exit_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _room_locked or _horde_active or _door_transition_cd > 0.0:
		return
	var exit_name: String = ""
	for child in $DoorExits.get_children():
		if child is Area2D and child.overlaps_body(body):
			exit_name = child.name.replace("Exit", "")
			break

	if exit_name.is_empty():
		return

	var room: Dictionary = _floor_rooms.get(_current_coord, {})
	var doors: Dictionary = room.get("doors", {})
	if not doors.has(exit_name):
		return

	var target_coord: Vector2i = doors[exit_name]
	var entry_dir: String = OPPOSITE_DIR.get(exit_name, "South")
	var spawn_pos: Vector2 = ENTRY_SPAWN_POS.get(entry_dir, Vector2(480, 445))
	call_deferred("_enter_room", target_coord, spawn_pos)


func _on_floor_changed(new_floor: int, _name: String, _topic: String) -> void:
	_apply_floor_theme(new_floor)


func _emit_map_update() -> void:
	EventBus.floor_map_updated.emit(_floor_rooms, _current_coord, _stairs_unlocked, MathEngine.current_floor)
