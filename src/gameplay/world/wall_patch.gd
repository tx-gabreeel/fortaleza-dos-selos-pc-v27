extends Node2D
## Painel discreto de pedra para direções sem sala conectada.
## A colisão da abertura continua sendo controlada por DoorBarriers.
## Não usa contornos verdes, cianos ou cores de destaque.

var _patch_size: Vector2 = Vector2(112.0, 48.0)
var _stone_color: Color = Color("#303936")
var _mortar_color: Color = Color("#171E1B")


func configurar(direcao: String, _tema: Dictionary) -> void:
	_patch_size = Vector2(112.0, 48.0)
	rotation = 0.0
	if direcao == "West" or direcao == "East":
		rotation = PI / 2.0
	queue_redraw()


func _draw() -> void:
	var rect: Rect2 = Rect2(-_patch_size * 0.5, _patch_size)
	# Preenchimento de pedra neutra. Não desenha moldura colorida.
	draw_rect(rect, _stone_color, true)
	# Juntas discretas, sem brilho, para o fechamento parecer alvenaria.
	draw_line(
		Vector2(-_patch_size.x * 0.5 + 4.0, 0.0),
		Vector2(_patch_size.x * 0.5 - 4.0, 0.0),
		_mortar_color,
		1.5
	)
	draw_line(
		Vector2(0.0, -_patch_size.y * 0.5 + 3.0),
		Vector2(0.0, 0.0),
		_mortar_color,
		1.0
	)
	draw_line(
		Vector2(-_patch_size.x * 0.25, 0.0),
		Vector2(-_patch_size.x * 0.25, _patch_size.y * 0.5 - 3.0),
		_mortar_color,
		1.0
	)
	draw_line(
		Vector2(_patch_size.x * 0.25, 0.0),
		Vector2(_patch_size.x * 0.25, _patch_size.y * 0.5 - 3.0),
		_mortar_color,
		1.0
	)
