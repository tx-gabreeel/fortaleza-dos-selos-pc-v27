extends Area2D
class_name CenterRuneAltar
## Círculo Rúnico de Selo Individual com brilho estático e sem pulsação.
## Após limpar os inimigos da sala, o jogador pisa no círculo e pressiona [E]
## para decifrar o selo desta sala.

var _player_in_range: bool = false
var _room_id: String = ""
var _is_solved: bool = false
var _seal_diamond: Polygon2D

@onready var ring_glow: Polygon2D = $RingGlow


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.question_answered.connect(_on_question_answered)
	_build_center_diamond()


func configure_for_room(room_id: String, solved: bool) -> void:
	_room_id = room_id
	_is_solved = solved
	_update_diamond_visual()
	if _player_in_range:
		_refresh_prompt()


func _build_center_diamond() -> void:
	if _seal_diamond and is_instance_valid(_seal_diamond):
		return
	_seal_diamond = Polygon2D.new()
	_seal_diamond.polygon = PackedVector2Array([
		Vector2(0, -14), Vector2(14, 0), Vector2(0, 14), Vector2(-14, 0)
	])
	_seal_diamond.position = Vector2(0, 0)
	add_child(_seal_diamond)
	_update_diamond_visual()


func _update_diamond_visual() -> void:
	if not _seal_diamond:
		return
	if _is_solved:
		_seal_diamond.color = Color(0.28, 0.98, 0.65, 0.95)
		_seal_diamond.scale = Vector2(1.15, 1.15)
		ring_glow.color = Color(0.18, 0.62, 0.43, 0.24)
	else:
		_seal_diamond.color = Color(0.32, 0.92, 1.0, 0.92)
		_seal_diamond.scale = Vector2.ONE
		ring_glow.color = Color(0.15, 0.48, 0.58, 0.24)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not _player_in_range:
		return
	if event.is_action_pressed("interact"):
		if get_tree().get_nodes_in_group("enemies").size() > 0:
			EventBus.toast_requested.emit("Derrote todos os fantasmas antes de ativar o Selo!", Color(0.88, 0.45, 0.98))
			return
		if _is_solved:
			if MathEngine.can_advance_floor():
				EventBus.toast_requested.emit("Todos os selos deste andar foram purificados! Suba pela Escada!", Color(0.99, 0.88, 0.28))
			else:
				var rem: int = MathEngine.get_required_for_current_floor() - MathEngine.floor_solved
				EventBus.toast_requested.emit("Selo desta sala já purificado! Explore o mapa (falta %d)." % rem, Color(0.38, 0.92, 0.72))
			return
		EventBus.interact_prompt_changed.emit(false, "")
		MathEngine.request_question(_room_id)


func _on_question_answered(correct: bool, _q_data: Dictionary, answered_room_id: String) -> void:
	if correct and answered_room_id == _room_id:
		_is_solved = true
		_update_diamond_visual()
		if _player_in_range:
			_refresh_prompt()


func _refresh_prompt() -> void:
	if _is_solved:
		if MathEngine.can_advance_floor():
			EventBus.interact_prompt_changed.emit(true, "Selo purificado! Suba pela Escada na sala.")
		else:
			EventBus.interact_prompt_changed.emit(true, "Selo desta sala purificado! Explore as outras salas.")
	else:
		EventBus.interact_prompt_changed.emit(true, "[E] Decifrar Selo desta Sala")


func _on_body_entered(body: Node2D) -> void:
	if not visible:
		return
	if body.is_in_group("player"):
		_player_in_range = true
		_refresh_prompt()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		EventBus.interact_prompt_changed.emit(false, "")
