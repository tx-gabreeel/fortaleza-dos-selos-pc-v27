class_name BlessingPool
extends RefCounted

const BLESSINGS: Array[Dictionary] = [
	{
		"id": "bow_multishot",
		"title": "Disparo Duplo",
		"desc": "Dispara +1 flecha em leque (10°) com 75% do dano por flecha.",
		"stat": "multishot",
		"value": 1
	},
	{
		"id": "bow_charge_speed",
		"title": "Corda Tensionada",
		"desc": "+25% de velocidade para carregar o arco e +12% de cadência.",
		"stat": "draw_speed",
		"value": 0.25
	},
	{
		"id": "dash_cooldown",
		"title": "Passos Etéreos",
		"desc": "Reduz a recarga da esquiva em 20% e aumenta velocidade em +8%.",
		"stat": "dash_cd_mult",
		"value": 0.80
	},
	{
		"id": "vital_regen",
		"title": "Selo da Vitalidade",
		"desc": "Aumenta a vida máxima em +1 coração e cura 2 corações agora.",
		"stat": "max_hp",
		"value": 1
	},
	{
		"id": "piercing_arrow",
		"title": "Ponta de Mithril",
		"desc": "Flechas atravessam +1 inimigo extra e ganham +0.25 de dano.",
		"stat": "pierce",
		"value": 1
	},
	{
		"id": "mana_flow",
		"title": "Fonte Arcana",
		"desc": "+25 de Mana máxima, restaura toda a Mana e acelera regeneração.",
		"stat": "mana_flow",
		"value": 25.0
	}
]


static func draw_three() -> Array[Dictionary]:
	var copy: Array[Dictionary] = []
	for item in BLESSINGS:
		copy.append(item.duplicate(true))
	copy.shuffle()
	return copy.slice(0, 3)
