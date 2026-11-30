extends Node2D
## Marcador invisível de uma passagem conectada.
## A detecção de entrada continua em DungeonRoom/DoorExits (Area2D).
## Este nó não desenha molduras, retângulos nem arcos sobre a porta.

func configurar(direcao: String, _tema: Dictionary) -> void:
	match direcao:
		"South":
			rotation = PI
		"West":
			rotation = -PI / 2.0
		"East":
			rotation = PI / 2.0
		_:
			rotation = 0.0
