extends Node
## Motor de Análise Combinatória: gerencia os 5 andares (1+2+2+3+4 = 12 acertos),
## sorteio sem repetição (Shuffle Bag) e invocação de hordas em caso de erro.

const REQUIRED_PER_FLOOR: Array[int] = [1, 2, 2, 3, 4] # Total = 12 selos
const REQUIRED_TOTAL_SEALS: int = 12

const FLOOR_METADATA: Array[Dictionary] = [
	{
		"floor": 1,
		"name": "Raízes Esquecidas",
		"topic": "Princípio Fundamental da Contagem",
		"tint": Color(1.0, 1.0, 1.0)
	},
	{
		"floor": 2,
		"name": "Catacumbas Azuis",
		"topic": "Permutação Simples e com Repetição",
		"tint": Color(0.88, 0.95, 1.08)
	},
	{
		"floor": 3,
		"name": "Arquivo Arcano",
		"topic": "Arranjo e Combinação",
		"tint": Color(1.04, 0.92, 1.08)
	},
	{
		"floor": 4,
		"name": "Forja Abissal",
		"topic": "Contagem com Restrições",
		"tint": Color(1.12, 0.90, 0.85)
	},
	{
		"floor": 5,
		"name": "Santuário dos Selos",
		"topic": "Integração de Conceitos",
		"tint": Color(1.08, 1.04, 0.86)
	}
]

var current_floor: int = 1
var floor_solved: int = 0
var total_solved: int = 0
var campaign_completed: bool = false

var _banks: Dictionary = {}
var _shuffle_bags: Dictionary = {}
var _room_failures: Dictionary = {}

var _active_question: Dictionary = {}
var _active_room_id: String = ""


func _ready() -> void:
	_load_all_question_banks()


func _load_all_question_banks() -> void:
	for f in range(1, 6):
		var path: String = "res://assets/data/questions/fase%d.json" % f
		if FileAccess.file_exists(path):
			var file := FileAccess.open(path, FileAccess.READ)
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary and parsed.has("questoes"):
				_banks[f] = parsed["questoes"]
			elif parsed is Array:
				_banks[f] = parsed
			else:
				_banks[f] = []
		else:
			_banks[f] = []
		_refill_bag(f)


func _refill_bag(floor_num: int) -> void:
	var source: Array = _banks.get(floor_num, [])
	var bag: Array = source.duplicate(true)
	bag.shuffle()
	_shuffle_bags[floor_num] = bag


func start_new_campaign() -> void:
	current_floor = 1
	floor_solved = 0
	total_solved = 0
	campaign_completed = false
	_room_failures.clear()
	_active_question.clear()
	_active_room_id = ""
	for f in range(1, 6):
		_refill_bag(f)
	_emit_floor_signals()


func get_required_for_current_floor() -> int:
	return REQUIRED_PER_FLOOR[clampi(current_floor - 1, 0, 4)]


func get_current_floor_meta() -> Dictionary:
	return FLOOR_METADATA[clampi(current_floor - 1, 0, 4)]


func can_advance_floor() -> bool:
	return floor_solved >= get_required_for_current_floor()


func advance_to_next_floor() -> bool:
	if GameState.run_finished or campaign_completed or not can_advance_floor():
		return false
	if current_floor >= 5:
		if total_solved < REQUIRED_TOTAL_SEALS:
			return false
		campaign_completed = true
		GameState.complete_campaign()
		EventBus.game_won.emit()
		return true
	current_floor += 1
	floor_solved = 0
	_emit_floor_signals()
	return true


func request_question(room_id: String) -> void:
	if GameState.run_finished or campaign_completed:
		return
	if not _shuffle_bags.has(current_floor) or _shuffle_bags[current_floor].is_empty():
		_refill_bag(current_floor)

	var bag: Array = _shuffle_bags[current_floor]
	if bag.is_empty():
		push_warning("Banco de questões vazio para o andar %d" % current_floor)
		return

	_active_question = bag.pop_back()
	_active_room_id = room_id
	EventBus.question_requested.emit(_active_question, room_id)


func submit_answer(selected_index: int) -> bool:
	if GameState.run_finished or campaign_completed:
		return false
	if _active_question.is_empty():
		return false

	var correct_idx: int = int(_active_question.get("correta", -1))
	var is_correct: bool = (selected_index == correct_idx)
	var q_copy: Dictionary = _active_question.duplicate(true)
	var r_id: String = _active_room_id

	if is_correct:
		floor_solved += 1
		total_solved += 1
		_emit_floor_signals()
		GameState.add_coins(5)
		GameState.mana = minf(GameState.max_mana, GameState.mana + 30.0)
		EventBus.player_stats_changed.emit()
		EventBus.question_answered.emit(true, q_copy, r_id)
	else:
		_room_failures[r_id] = int(_room_failures.get(r_id, 0)) + 1
		EventBus.question_answered.emit(false, q_copy, r_id)
		var reached_game_over: bool = GameState.register_wrong_answer()
		_active_question.clear()
		if reached_game_over:
			return false

		var fails_here: int = _room_failures[r_id]
		var diff_score: float = (current_floor - 1) * 0.55 + (fails_here - 1) * 0.75 + GameState.instabilidade * 0.3
		var enemy_count: int = clampi(roundi(3.0 + diff_score * 2.0), 3, 12)
		EventBus.room_lock_changed.emit(true)
		EventBus.horde_triggered.emit(diff_score, enemy_count)
		return false

	_active_question.clear()
	return true


func _emit_floor_signals() -> void:
	var meta: Dictionary = get_current_floor_meta()
	EventBus.floor_changed.emit(current_floor, meta["name"], meta["topic"])
	EventBus.seal_progress_changed.emit(floor_solved, get_required_for_current_floor(), total_solved)
