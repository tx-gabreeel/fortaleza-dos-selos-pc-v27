class_name FloorThemeConfig
extends RefCounted
## Configuração visual dos cinco andares e fundos por imagem da Fortaleza dos Selos (v21).
## Alinhado às coordenadas exatas de dungeon_room.tscn (960x716).

const FLOOR_RECT := Rect2(80.0, 102.0, 800.0, 514.0)
const ROOM_CENTER := Vector2(480.0, 358.0)

const PILLAR_BASES := [
	Vector2(280.0, 234.0),
	Vector2(680.0, 234.0),
	Vector2(280.0, 522.0),
	Vector2(680.0, 522.0),
]

const PILLAR_CAPS := [
	Vector2(280.0, 179.0),
	Vector2(680.0, 179.0),
	Vector2(280.0, 469.0),
	Vector2(680.0, 469.0),
]

# Fundos enviados para a versão 21. As cinco imagens foram preparadas em 16:9.
const BACKGROUND_FLOOR_1: Texture2D = preload("res://assets/tilesets/floor_1_roots.jpg")
const BACKGROUND_FLOOR_2: Texture2D = preload("res://assets/tilesets/floor_2_catacombs.jpg")
const BACKGROUND_FLOOR_3: Texture2D = preload("res://assets/tilesets/floor_3_arcane_archive.jpg")
const BACKGROUND_FLOOR_4: Texture2D = preload("res://assets/tilesets/floor_4_abyssal_forge.jpg")
const BACKGROUND_FLOOR_5: Texture2D = preload("res://assets/tilesets/floor_5_seal_sanctuary.jpg")

const THEMES := {
	1: {
		"name": "Raízes Esquecidas",
		"bg_tint": Color(0.92, 1.0, 0.94, 1.0),
		"ambient": Color(0.84, 0.92, 0.87, 1.0),
		"torch_color": Color(1.0, 0.74, 0.36, 1.0),
		"torch_energy": 0.74,
		"altar_color": Color(0.32, 0.90, 0.76, 1.0),
		"primary": Color("#34D399"),
		"secondary": Color("#065F46"),
		"accent": Color("#A7F3D0"),
		"particle_color": Color(0.45, 0.92, 0.72, 0.38),
		"particle_gravity": Vector2(4.0, -10.0),
		"particle_amount": 24,
	},
	2: {
		"name": "Catacumbas Azuis",
		"bg_tint": Color(0.68, 0.84, 1.0, 1.0),
		"ambient": Color(0.70, 0.84, 0.98, 1.0),
		"torch_color": Color(0.24, 0.82, 1.0, 1.0),
		"torch_energy": 0.82,
		"altar_color": Color(0.38, 0.92, 1.0, 1.0),
		"primary": Color("#38BDF8"),
		"secondary": Color("#0C4A6E"),
		"accent": Color("#BAE6FD"),
		"particle_color": Color(0.32, 0.85, 0.98, 0.34),
		"particle_gravity": Vector2(0.0, 14.0),
		"particle_amount": 28,
	},
	3: {
		"name": "Arquivo Arcano",
		"bg_tint": Color(0.84, 0.76, 1.0, 1.0),
		"ambient": Color(0.82, 0.76, 0.97, 1.0),
		"torch_color": Color(0.78, 0.48, 1.0, 1.0),
		"torch_energy": 0.80,
		"altar_color": Color(0.98, 0.82, 0.25, 1.0),
		"primary": Color("#FACC15"),
		"secondary": Color("#2E1065"),
		"accent": Color("#C084FC"),
		"particle_color": Color(0.98, 0.82, 0.22, 0.42),
		"particle_gravity": Vector2(0.0, -14.0),
		"particle_amount": 30,
	},
	4: {
		"name": "Forja Abissal",
		"bg_tint": Color(0.86, 0.68, 0.62, 1.0),
		"ambient": Color(0.95, 0.75, 0.66, 1.0),
		"torch_color": Color(1.0, 0.44, 0.12, 1.0),
		"torch_energy": 0.92,
		"altar_color": Color(0.98, 0.45, 0.14, 1.0),
		"primary": Color("#F97316"),
		"secondary": Color("#450A0A"),
		"accent": Color("#FDE047"),
		"particle_color": Color(1.0, 0.48, 0.12, 0.62),
		"particle_gravity": Vector2(8.0, -34.0),
		"particle_amount": 40,
	},
	5: {
		"name": "Santuário dos Selos",
		"bg_tint": Color(0.76, 0.84, 1.0, 1.0),
		"ambient": Color(0.84, 0.90, 1.0, 1.0),
		"torch_color": Color(1.0, 0.90, 0.42, 1.0),
		"torch_energy": 0.86,
		"altar_color": Color(0.99, 0.88, 0.28, 1.0),
		"primary": Color("#FDE047"),
		"secondary": Color("#172554"),
		"accent": Color("#22D3EE"),
		"particle_color": Color(0.99, 0.88, 0.32, 0.48),
		"particle_gravity": Vector2(0.0, -20.0),
		"particle_amount": 36,
	},
}


static func get_theme(floor_num: int) -> Dictionary:
	return THEMES.get(clampi(floor_num, 1, 5), THEMES[1])


static func get_background_texture(floor_num: int) -> Texture2D:
	match clampi(floor_num, 1, 5):
		1:
			return BACKGROUND_FLOOR_1
		2:
			return BACKGROUND_FLOOR_2
		3:
			return BACKGROUND_FLOOR_3
		4:
			return BACKGROUND_FLOOR_4
		5:
			return BACKGROUND_FLOOR_5
	return BACKGROUND_FLOOR_1


## Desenha o piso temático, ornamentos centrais e mobília encostada nas paredes.
static func draw_floor_underlay(canvas: CanvasItem, floor_num: int, anim_time: float) -> void:
	var f := clampi(floor_num, 1, 5)
	var t := get_theme(f)

	match f:
		1:
			_draw_floor_1_roots(canvas, t)
		2:
			_draw_floor_2_catacombs(canvas, t, anim_time)
		3:
			_draw_floor_3_arcane_archive(canvas, t, anim_time)
		4:
			_draw_floor_4_abyssal_forge(canvas, t, anim_time)
		5:
			_draw_floor_5_seal_sanctuary(canvas, t, anim_time)


## Desenha detalhes no topo dos 4 pilares estruturais (z_index = 6).
static func draw_pillar_caps(canvas: CanvasItem, floor_num: int, anim_time: float) -> void:
	var f := clampi(floor_num, 1, 5)
	var t := get_theme(f)
	var pulse := 0.65 + 0.35 * sin(anim_time * 3.0)

	for cap in PILLAR_CAPS:
		match f:
			1:
				# Vinhas e musgo no topo dos pilares
				canvas.draw_rect(Rect2(cap + Vector2(-24, -14), Vector2(48, 8)), Color(0.16, 0.45, 0.28, 0.72), true)
				canvas.draw_rect(Rect2(cap + Vector2(-20, -6), Vector2(10, 12)), Color(0.20, 0.56, 0.34, 0.68), true)
				canvas.draw_rect(Rect2(cap + Vector2(12, -6), Vector2(8, 10)), Color(0.20, 0.56, 0.34, 0.68), true)
			2:
				# Runa funerária ciano brilhante no topo do pilar
				canvas.draw_rect(Rect2(cap + Vector2(-22, -16), Vector2(44, 24)), Color(0.22, 0.74, 0.97, 0.55), false, 2.0)
				canvas.draw_line(cap + Vector2(0, -11), cap + Vector2(0, 3), t["accent"] * Color(1, 1, 1, pulse), 2.0)
				canvas.draw_line(cap + Vector2(-6, -5), cap + Vector2(6, -5), t["accent"] * Color(1, 1, 1, pulse), 2.0)
			3:
				# Coroa dourada arcana com gema violeta
				canvas.draw_rect(Rect2(cap + Vector2(-24, -16), Vector2(48, 24)), t["primary"] * Color(1, 1, 1, 0.65), false, 2.0)
				canvas.draw_circle(cap + Vector2(0, -4), 5.0, t["accent"] * Color(1, 1, 1, pulse))
			4:
				# Braseiro incandescente no topo do pilar
				canvas.draw_rect(Rect2(cap + Vector2(-22, -16), Vector2(44, 22)), Color(0.12, 0.10, 0.10, 0.85), true)
				canvas.draw_rect(Rect2(cap + Vector2(-16, -12), Vector2(32, 14)), Color(0.96, 0.32, 0.08, 0.75 * pulse), true)
				canvas.draw_rect(Rect2(cap + Vector2(-10, -9), Vector2(20, 8)), Color(0.99, 0.82, 0.22, 0.85 * pulse), true)
			5:
				# Auréola celestial dourada no topo do pilar
				canvas.draw_arc(cap + Vector2(0, -6), 18.0, 0.0, TAU, 32, t["primary"] * Color(1, 1, 1, 0.75 * pulse), 2.0)
				canvas.draw_circle(cap + Vector2(0, -6), 4.5, t["accent"])


# ==============================================================================
# ANDAR 1: RAÍZES ESQUECIDAS
# ==============================================================================
static func _draw_floor_1_roots(canvas: CanvasItem, t: Dictionary) -> void:
	var moss_spots: Array[Rect2] = [
		Rect2(96, 118, 64, 38),
		Rect2(800, 118, 64, 38),
		Rect2(96, 560, 64, 38),
		Rect2(800, 560, 64, 38),
	]
	for spot in moss_spots:
		canvas.draw_rect(spot, Color(0.12, 0.36, 0.24, 0.28), true)
		canvas.draw_rect(spot.grow(-8.0), Color(0.20, 0.52, 0.34, 0.22), true)

	for base in PILLAR_BASES:
		canvas.draw_circle(base + Vector2(0, 12), 38.0, t["primary"] * Color(1, 1, 1, 0.14))


# ==============================================================================
# ANDAR 2: CATACUMBAS AZUIS
# ==============================================================================
static func _draw_floor_2_catacombs(canvas: CanvasItem, t: Dictionary, anim_time: float) -> void:
	var wave := 0.26 + 0.08 * sin(anim_time * 2.6)
	var water_col := Color(0.12, 0.62, 0.92, wave)
	var foam_col := Color(0.65, 0.92, 1.0, wave + 0.14)

	# Canais de água espectral contornando o salão sem bloquear as portas
	var channels: Array[Rect2] = [
		Rect2(116, 128, 250, 18),
		Rect2(594, 128, 250, 18),
		Rect2(116, 570, 250, 18),
		Rect2(594, 570, 250, 18),
		Rect2(116, 146, 18, 122),
		Rect2(116, 448, 18, 122),
		Rect2(826, 146, 18, 122),
		Rect2(826, 448, 18, 122),
	]
	for ch in channels:
		canvas.draw_rect(ch, water_col, true)
		canvas.draw_rect(ch, foam_col, false, 1.5)

	# Lajes funerárias centrais
	var crypt_rect := Rect2(356, 256, 248, 204)
	canvas.draw_rect(crypt_rect, Color(0.06, 0.16, 0.26, 0.30), true)
	canvas.draw_rect(crypt_rect, t["primary"] * Color(1, 1, 1, 0.32), false, 2.0)

	# Sarcófagos de pedra encostados na parede norte (fora do vão da porta x=392..568)
	var sarcophagi_north: Array[Vector2] = [
		Vector2(175, 74), Vector2(325, 74), Vector2(635, 74), Vector2(785, 74)
	]
	for pos in sarcophagi_north:
		var r := Rect2(pos - Vector2(22, 16), Vector2(44, 32))
		canvas.draw_rect(r, Color("#0F2942"), true)
		canvas.draw_rect(r.grow(-4.0), Color("#1E4970"), true)
		canvas.draw_rect(r, t["primary"] * Color(1, 1, 1, 0.75), false, 1.5)
		canvas.draw_line(pos + Vector2(0, -8), pos + Vector2(0, 8), t["accent"], 2.0)
		canvas.draw_line(pos + Vector2(-5, -2), pos + Vector2(5, -2), t["accent"], 2.0)

	for base in PILLAR_BASES:
		canvas.draw_rect(Rect2(base - Vector2(38, 28), Vector2(76, 62)), t["primary"] * Color(1, 1, 1, 0.22), false, 2.0)


# ==============================================================================
# ANDAR 3: ARQUIVO ARCANO
# ==============================================================================
static func _draw_floor_3_arcane_archive(canvas: CanvasItem, t: Dictionary, anim_time: float) -> void:
	var shimmer := 0.28 + 0.10 * sin(anim_time * 2.2)

	# Tapete arcano violeta-real no centro com moldura dupla dourada
	var carpet := Rect2(320, 232, 320, 252)
	canvas.draw_rect(carpet, Color(0.20, 0.10, 0.38, 0.42), true)
	canvas.draw_rect(carpet, t["primary"] * Color(1, 1, 1, 0.52), false, 2.5)
	canvas.draw_rect(carpet.grow(-8.0), t["accent"] * Color(1, 1, 1, 0.35), false, 1.5)

	# Passadeiras arcanas até as 4 portas
	canvas.draw_rect(Rect2(444, 102, 72, 130), Color(0.22, 0.11, 0.40, 0.32), true)
	canvas.draw_rect(Rect2(444, 484, 72, 132), Color(0.22, 0.11, 0.40, 0.32), true)
	canvas.draw_rect(Rect2(80, 324, 240, 68), Color(0.22, 0.11, 0.40, 0.32), true)
	canvas.draw_rect(Rect2(640, 324, 240, 68), Color(0.22, 0.11, 0.40, 0.32), true)

	# Anéis astrológicos concêntricos ao redor do Altar Central
	canvas.draw_arc(ROOM_CENTER, 108.0, 0.0, TAU, 64, t["primary"] * Color(1, 1, 1, shimmer + 0.15), 2.0)
	canvas.draw_arc(ROOM_CENTER, 76.0, 0.0, TAU, 48, t["accent"] * Color(1, 1, 1, shimmer + 0.12), 1.5)

	# Estantes de livros antigos encostadas na parede norte
	var shelves_x: Array[float] = [145.0, 215.0, 315.0, 645.0, 745.0, 815.0]
	var book_colors: Array[Color] = [
		Color("#EF4444"), Color("#38BDF8"), Color("#FACC15"), Color("#A855F7"), Color("#34D399")
	]
	for sx in shelves_x:
		var shelf := Rect2(sx - 26.0, 56.0, 52.0, 38.0)
		canvas.draw_rect(shelf, Color("#24123B"), true)
		canvas.draw_rect(shelf, t["primary"] * Color(1, 1, 1, 0.8), false, 1.5)
		canvas.draw_line(Vector2(shelf.position.x + 2, 75.0), Vector2(shelf.end.x - 2, 75.0), t["primary"], 1.5)
		for b in range(6):
			var bx := shelf.position.x + 5.0 + float(b) * 7.0
			var col := book_colors[(int(sx) + b) % book_colors.size()]
			canvas.draw_rect(Rect2(bx, 60.0, 5.0, 12.0), col, true)
			canvas.draw_rect(Rect2(bx, 78.0, 5.0, 12.0), book_colors[(b + 2) % book_colors.size()], true)


# ==============================================================================
# ANDAR 4: FORJA ABISSAL
# ==============================================================================
static func _draw_floor_4_abyssal_forge(canvas: CanvasItem, _t: Dictionary, anim_time: float) -> void:
	var heat := 0.45 + 0.35 * sin(anim_time * 3.4)
	var lava_glow := Color(0.98, 0.38, 0.08, heat)
	var lava_core := Color(1.0, 0.82, 0.24, heat * 0.85)

	# Fissuras de magma atravessando o piso de basalto
	var cracks: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(115, 145), Vector2(210, 195), Vector2(245, 255), Vector2(345, 315)]),
		PackedVector2Array([Vector2(845, 145), Vector2(750, 195), Vector2(715, 255), Vector2(615, 315)]),
		PackedVector2Array([Vector2(115, 575), Vector2(210, 525), Vector2(255, 465), Vector2(355, 405)]),
		PackedVector2Array([Vector2(845, 575), Vector2(750, 525), Vector2(705, 465), Vector2(605, 405)]),
		PackedVector2Array([Vector2(360, 145), Vector2(410, 210), Vector2(390, 275)]),
		PackedVector2Array([Vector2(600, 145), Vector2(550, 210), Vector2(570, 275)]),
	]
	for line in cracks:
		canvas.draw_polyline(line, lava_glow, 5.0)
		canvas.draw_polyline(line, lava_core, 1.8)

	# Grelhas de ferro forjado perto das entradas
	var grates: Array[Rect2] = [
		Rect2(444, 118, 72, 24),
		Rect2(444, 574, 72, 24),
	]
	for g in grates:
		canvas.draw_rect(g, Color(0.08, 0.07, 0.07, 0.72), true)
		canvas.draw_rect(g, Color(0.42, 0.38, 0.36, 0.75), false, 2.0)
		for i in range(1, 6):
			var gx := g.position.x + (g.size.x / 6.0) * float(i)
			canvas.draw_line(Vector2(gx, g.position.y), Vector2(gx, g.end.y), Color(0.42, 0.38, 0.36, 0.75), 1.5)

	# Fornalhas incandescentes na parede norte
	var forges_x: Array[float] = [175.0, 325.0, 635.0, 785.0]
	for fx in forges_x:
		var hearth := Rect2(fx - 24.0, 58.0, 48.0, 34.0)
		canvas.draw_rect(hearth, Color("#1C1917"), true)
		canvas.draw_rect(hearth.grow(-6.0), Color(0.95, 0.32, 0.06, 0.65 + 0.25 * sin(anim_time * 4.0 + fx)), true)
		canvas.draw_rect(hearth, Color("#78716C"), false, 2.0)


# ==============================================================================
# ANDAR 5: SANTUÁRIO DOS SELOS
# ==============================================================================
static func _draw_floor_5_seal_sanctuary(canvas: CanvasItem, t: Dictionary, anim_time: float) -> void:
	var pulse: float = 0.42 + 0.16 * sin(anim_time * 2.4)
	# Os valores do Dictionary são Variant; tipamos as cores antes de aplicar o pulso.
	var primary_color: Color = t["primary"]
	var accent_color: Color = t["accent"]
	var gold: Color = primary_color * Color(1.0, 1.0, 1.0, pulse)
	var cyan: Color = accent_color * Color(1.0, 1.0, 1.0, pulse * 0.9)

	# Caminhos cerimoniais dourados conectando as 4 portas ao Santuário
	canvas.draw_rect(Rect2(452, 102, 56, 514), Color(0.07, 0.13, 0.28, 0.42), true)
	canvas.draw_rect(Rect2(80, 330, 800, 56), Color(0.07, 0.13, 0.28, 0.42), true)
	canvas.draw_line(Vector2(452, 102), Vector2(452, 616), gold, 1.5)
	canvas.draw_line(Vector2(508, 102), Vector2(508, 616), gold, 1.5)
	canvas.draw_line(Vector2(80, 330), Vector2(880, 330), gold, 1.5)
	canvas.draw_line(Vector2(80, 386), Vector2(880, 386), gold, 1.5)

	# Mandala octogonal dourada e ciana no centro da sala
	canvas.draw_arc(ROOM_CENTER, 134.0, 0.0, TAU, 64, gold, 2.5)
	canvas.draw_arc(ROOM_CENTER, 96.0, 0.0, TAU, 64, cyan, 2.0)

	var star_pts := PackedVector2Array()
	for i in range(8):
		var ang := (TAU / 8.0) * float(i)
		star_pts.append(ROOM_CENTER + Vector2.from_angle(ang) * 134.0)
	for i in range(8):
		canvas.draw_line(star_pts[i], star_pts[(i + 3) % 8], gold, 1.5)

	# Monolitos rúnicos na parede norte
	var monoliths_x: Array[float] = [175.0, 325.0, 635.0, 785.0]
	for mx in monoliths_x:
		var m_rect := Rect2(mx - 18.0, 54.0, 36.0, 40.0)
		canvas.draw_rect(m_rect, Color("#0F172A"), true)
		canvas.draw_rect(m_rect, t["primary"] * Color(1, 1, 1, 0.85), false, 2.0)
		var c := m_rect.get_center()
		var diamond := PackedVector2Array([
			c + Vector2(0, -10), c + Vector2(7, 0), c + Vector2(0, 10), c + Vector2(-7, 0)
		])
		canvas.draw_colored_polygon(diamond, t["accent"] * Color(1, 1, 1, 0.85))
