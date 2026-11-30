extends Control
class_name FloorMinimap
## Minimapa procedural do andar: exibe salas visitadas, adjacentes descobertas,
## salas com Selos e posição atual.

const CELL_SIZE := 20
const CELL_GAP := 6

var _rooms_data: Dictionary = {}
var _current_coord: Vector2i = Vector2i.ZERO
var _stairs_unlocked: bool = false
var _floor_num: int = 1


func _ready() -> void:
	custom_minimum_size = Vector2(186, 138)
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -204
	offset_top = 70
	offset_right = -18
	offset_bottom = 208
	EventBus.floor_map_updated.connect(_on_floor_map_updated)


func _on_floor_map_updated(rooms_data: Dictionary, current_coord: Vector2i, stairs_unlocked: bool, floor_num: int) -> void:
	_rooms_data = rooms_data.duplicate(true)
	_current_coord = current_coord
	_stairs_unlocked = stairs_unlocked
	_floor_num = floor_num
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.09, 0.15, 0.86), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.35, 0.72, 0.95, 0.65), false, 2.0)

	if _rooms_data.is_empty():
		return

	var min_c := Vector2i(999, 999)
	var max_c := Vector2i(-999, -999)
	for c in _rooms_data.keys():
		min_c.x = mini(min_c.x, c.x)
		min_c.y = mini(min_c.y, c.y)
		max_c.x = maxi(max_c.x, c.x)
		max_c.y = maxi(max_c.y, c.y)

	var grid_w := float((max_c.x - min_c.x + 1) * (CELL_SIZE + CELL_GAP) - CELL_GAP)
	var grid_h := float((max_c.y - min_c.y + 1) * (CELL_SIZE + CELL_GAP) - CELL_GAP)
	var origin := Vector2((size.x - grid_w) * 0.5, (size.y - grid_h) * 0.5)

	for c in _rooms_data.keys():
		var r: Dictionary = _rooms_data[c]
		if not r.get("discovered", false) and not r.get("visited", false):
			continue
		var p1 := origin + Vector2((c.x - min_c.x) * (CELL_SIZE + CELL_GAP) + CELL_SIZE * 0.5, (c.y - min_c.y) * (CELL_SIZE + CELL_GAP) + CELL_SIZE * 0.5)
		for neighbor in r.get("doors", {}).values():
			if _rooms_data.has(neighbor):
				var n_data: Dictionary = _rooms_data[neighbor]
				if n_data.get("discovered", false) or n_data.get("visited", false):
					var p2 := origin + Vector2((neighbor.x - min_c.x) * (CELL_SIZE + CELL_GAP) + CELL_SIZE * 0.5, (neighbor.y - min_c.y) * (CELL_SIZE + CELL_GAP) + CELL_SIZE * 0.5)
					draw_line(p1, p2, Color(0.55, 0.65, 0.80, 0.65), 2.5)

	for c in _rooms_data.keys():
		var r: Dictionary = _rooms_data[c]
		var visited: bool = r.get("visited", false)
		var discovered: bool = r.get("discovered", false)
		if not visited and not discovered:
			continue

		var pos := origin + Vector2((c.x - min_c.x) * (CELL_SIZE + CELL_GAP), (c.y - min_c.y) * (CELL_SIZE + CELL_GAP))
		var rect := Rect2(pos, Vector2(CELL_SIZE, CELL_SIZE))
		var center := pos + Vector2(CELL_SIZE * 0.5, CELL_SIZE * 0.5)

		var fill := Color(0.22, 0.27, 0.36, 0.90)
		if visited:
			fill = Color(0.30, 0.55, 0.78, 0.95)

		var has_seal: bool = r.get("has_seal", false)
		var seal_solved: bool = r.get("seal_solved", false)
		if has_seal:
			fill = Color(0.20, 0.78, 0.58, 0.95) if seal_solved else Color(0.84, 0.58, 0.20, 0.95)

		if c == _current_coord:
			fill = Color(0.99, 0.88, 0.28, 1.0)

		draw_rect(rect, fill, true)
		draw_rect(rect, Color(0.92, 0.95, 1.0, 0.85), false, 1.5)

		if has_seal:
			var d_col := Color(0.10, 0.22, 0.18) if seal_solved else Color(0.18, 0.95, 1.0)
			if c == _current_coord:
				d_col = Color(0.15, 0.18, 0.25)
			var pts := PackedVector2Array([
				center + Vector2(0, -4.5),
				center + Vector2(4.5, 0),
				center + Vector2(0, 4.5),
				center + Vector2(-4.5, 0),
			])
			draw_colored_polygon(pts, d_col)
