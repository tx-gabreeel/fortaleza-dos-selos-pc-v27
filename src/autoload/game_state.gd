extends Node
## Estado global de Kael e relógio da campanha.

signal campaign_timer_updated(seconds_left: int)

enum ArrowType {
	MADEIRA = 0,
	IGNEA = 1,
	CRISTAL = 2
}

const MAX_INSTABILIDADE: int = 6
const CAMPAIGN_TIME_LIMIT_SECONDS: float = 1800.0 # 30 minutos

var max_hearts: int = 5
var hearts: int = 5
var max_mana: float = 100.0
var mana: float = 100.0
var mana_regen_rate: float = 14.0

var coins: int = 10
var instabilidade: int = 0

var current_arrow: ArrowType = ArrowType.MADEIRA
var unlocked_arrows: Array[ArrowType] = [
	ArrowType.MADEIRA,
	ArrowType.IGNEA,
	ArrowType.CRISTAL
]

var move_speed_mult: float = 1.0
var bow_damage_bonus: float = 0.0
var charge_speed_mult: float = 1.0

var campaign_elapsed_seconds: float = 0.0
var campaign_timer_active: bool = false
var run_finished: bool = false
var game_over_reason: String = ""
var _last_timer_signal_second: int = -1


func _ready() -> void:
	# O relógio da campanha continua contando enquanto o modal de questão pausa o mundo.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if run_finished:
		return

	if campaign_timer_active:
		campaign_elapsed_seconds = minf(
			CAMPAIGN_TIME_LIMIT_SECONDS,
			campaign_elapsed_seconds + delta
		)
		var remaining: int = get_remaining_time_seconds()
		if remaining != _last_timer_signal_second:
			_last_timer_signal_second = remaining
			campaign_timer_updated.emit(remaining)
		if campaign_elapsed_seconds >= CAMPAIGN_TIME_LIMIT_SECONDS:
			_trigger_game_over("time")
			return

	# A regeneração é parte do gameplay e não avança enquanto o mundo está pausado.
	if not get_tree().paused and hearts > 0 and mana < max_mana:
		mana = minf(max_mana, mana + mana_regen_rate * delta)
		EventBus.player_stats_changed.emit()


func reset_run() -> void:
	max_hearts = 5
	hearts = 5
	max_mana = 100.0
	mana = 100.0
	mana_regen_rate = 14.0
	coins = 10
	instabilidade = 0
	current_arrow = ArrowType.MADEIRA
	unlocked_arrows.clear()
	unlocked_arrows.append(ArrowType.MADEIRA)
	unlocked_arrows.append(ArrowType.IGNEA)
	unlocked_arrows.append(ArrowType.CRISTAL)
	move_speed_mult = 1.0
	bow_damage_bonus = 0.0
	charge_speed_mult = 1.0
	campaign_elapsed_seconds = 0.0
	campaign_timer_active = false
	run_finished = false
	game_over_reason = ""
	_last_timer_signal_second = -1
	EventBus.player_stats_changed.emit()
	EventBus.arrow_type_changed.emit(current_arrow)
	campaign_timer_updated.emit(int(CAMPAIGN_TIME_LIMIT_SECONDS))


func start_campaign_timer() -> void:
	campaign_elapsed_seconds = 0.0
	campaign_timer_active = true
	run_finished = false
	game_over_reason = ""
	_last_timer_signal_second = -1
	campaign_timer_updated.emit(int(CAMPAIGN_TIME_LIMIT_SECONDS))


func stop_campaign_timer() -> void:
	campaign_timer_active = false


func get_remaining_time_seconds() -> int:
	return maxi(0, ceili(CAMPAIGN_TIME_LIMIT_SECONDS - campaign_elapsed_seconds))


func register_wrong_answer() -> bool:
	if run_finished:
		return true
	instabilidade = mini(MAX_INSTABILIDADE, instabilidade + 1)
	EventBus.player_stats_changed.emit()
	if instabilidade >= MAX_INSTABILIDADE:
		_trigger_game_over("instability")
		return true
	return false


func _trigger_game_over(reason: String) -> void:
	if run_finished:
		return
	run_finished = true
	campaign_timer_active = false
	game_over_reason = reason
	EventBus.game_over.emit()


func complete_campaign() -> void:
	if run_finished:
		return
	run_finished = true
	campaign_timer_active = false


func take_damage(amount: int = 1) -> void:
	if run_finished:
		return
	hearts = maxi(0, hearts - amount)
	EventBus.player_stats_changed.emit()
	if hearts <= 0:
		_trigger_game_over("hearts")


func heal(amount: int = 1) -> void:
	if run_finished:
		return
	hearts = mini(max_hearts, hearts + amount)
	EventBus.player_stats_changed.emit()


func spend_mana(cost: float) -> bool:
	if run_finished or mana < cost:
		EventBus.toast_requested.emit("Mana insuficiente!", Color(0.38, 0.75, 0.98))
		return false
	mana -= cost
	EventBus.player_stats_changed.emit()
	return true


func add_coins(amount: int) -> void:
	if run_finished:
		return
	coins += amount
	EventBus.player_stats_changed.emit()


func set_arrow_type(new_type: ArrowType) -> void:
	if new_type in unlocked_arrows and current_arrow != new_type and not run_finished:
		current_arrow = new_type
		EventBus.arrow_type_changed.emit(current_arrow)


func cycle_arrow_type() -> void:
	var idx: int = unlocked_arrows.find(current_arrow)
	var next_idx: int = (idx + 1) % unlocked_arrows.size()
	set_arrow_type(unlocked_arrows[next_idx])
