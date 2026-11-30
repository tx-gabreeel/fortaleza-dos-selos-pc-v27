extends CanvasLayer
## HUD e tela de encerramento da campanha.
## O CanvasLayer continua ativo quando a árvore é pausada para exibir o final.

@onready var hearts_label: Label = $TopBar/LeftBox/HeartsLabel
@onready var mana_bar: ProgressBar = $TopBar/LeftBox/ManaBar
@onready var instab_label: Label = $TopBar/LeftBox/InstabLabel

@onready var floor_label: Label = $TopBar/CenterBox/FloorLabel
@onready var seal_label: Label = $TopBar/CenterBox/SealLabel

@onready var arrow_label: Label = $TopBar/RightBox/ArrowLabel
@onready var inventory_label: Label = $TopBar/RightBox/InventoryLabel
@onready var charge_bar: ProgressBar = $TopBar/RightBox/ChargeBar
@onready var timer_label: Label = $TopBar/RightBox/TimerLabel

@onready var prompt_label: Label = $BottomBox/PromptLabel
@onready var toast_label: Label = $BottomBox/ToastLabel

@onready var ending_backdrop: TextureRect = $EndingBackdrop
@onready var ending_shade: ColorRect = $EndingShade
@onready var end_panel: PanelContainer = $EndPanel
@onready var end_kicker: Label = $EndPanel/VBox/EndKicker
@onready var end_title: Label = $EndPanel/VBox/EndTitle
@onready var end_desc: Label = $EndPanel/VBox/EndDesc
@onready var end_stats: Label = $EndPanel/VBox/EndStats
@onready var end_credit: Label = $EndPanel/VBox/EndCredit
@onready var restart_btn: Button = $EndPanel/VBox/Actions/RestartBtn
@onready var menu_btn: Button = $EndPanel/VBox/Actions/MenuBtn
@onready var quit_btn: Button = $EndPanel/VBox/Actions/QuitBtn
@onready var floor_minimap: FloorMinimap = $FloorMinimap

const MAIN_MENU_PATH: String = "res://src/scenes/MainMenu.tscn"

var _toast_timer: float = 0.0
var _blessing_count: int = 0
var _blessing_names: PackedStringArray = PackedStringArray()
var _ending_shown: bool = false
var _ending_is_victory: bool = false
var _last_timer_value: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	end_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	restart_btn.process_mode = Node.PROCESS_MODE_ALWAYS
	menu_btn.process_mode = Node.PROCESS_MODE_ALWAYS
	quit_btn.process_mode = Node.PROCESS_MODE_ALWAYS

	EventBus.player_stats_changed.connect(_refresh_stats)
	EventBus.blessings_changed.connect(_on_blessings_changed)
	EventBus.arrow_type_changed.connect(_refresh_arrow)
	EventBus.charge_progress_changed.connect(_on_charge_progress_changed)
	EventBus.floor_changed.connect(_refresh_floor)
	EventBus.seal_progress_changed.connect(_refresh_seals)
	EventBus.interact_prompt_changed.connect(_on_prompt_changed)
	EventBus.toast_requested.connect(_on_toast_requested)
	EventBus.game_won.connect(_on_game_won)
	EventBus.game_over.connect(_on_game_over)
	GameState.campaign_timer_updated.connect(_on_campaign_timer_updated)

	restart_btn.pressed.connect(_on_restart_pressed)
	menu_btn.pressed.connect(_on_menu_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)

	ending_backdrop.visible = false
	ending_shade.visible = false
	end_panel.visible = false
	prompt_label.visible = false
	toast_label.visible = false
	_refresh_stats()
	_refresh_arrow(GameState.current_arrow)


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_label.visible = false
	var remaining: int = GameState.get_remaining_time_seconds()
	if remaining != _last_timer_value:
		_on_campaign_timer_updated(remaining)


func _on_charge_progress_changed(ratio: float) -> void:
	charge_bar.value = ratio * 100.0


func _on_campaign_timer_updated(seconds_left: int) -> void:
	_last_timer_value = seconds_left
	var minutes: int = int(seconds_left / 60)
	var seconds: int = seconds_left % 60
	timer_label.text = "Tempo %02d:%02d" % [minutes, seconds]
	timer_label.modulate = Color(1.0, 0.42, 0.36, 1.0) if seconds_left <= 60 else Color(0.88, 0.94, 1.0, 1.0)


func _on_blessings_changed(active_blessings: Array) -> void:
	_blessing_count = active_blessings.size()
	_blessing_names.clear()
	for blessing in active_blessings:
		_blessing_names.append(str(blessing.get("title", "")))
	_refresh_stats()


func _refresh_stats() -> void:
	var full_hearts: String = "♥".repeat(GameState.hearts)
	var empty_hearts: String = "♡".repeat(maxi(0, GameState.max_hearts - GameState.hearts))
	hearts_label.text = full_hearts + empty_hearts
	mana_bar.max_value = GameState.max_mana
	mana_bar.value = GameState.mana
	instab_label.text = "Instab.: %d/%d" % [GameState.instabilidade, GameState.MAX_INSTABILIDADE]
	if _blessing_count > 0:
		inventory_label.text = "Ouro: %d | Bênçãos: %d" % [GameState.coins, _blessing_count]
		inventory_label.tooltip_text = "Bênçãos ativas: " + ", ".join(_blessing_names)
	else:
		inventory_label.text = "Ouro: %d" % GameState.coins
		inventory_label.tooltip_text = ""


func _refresh_arrow(arrow_type: int) -> void:
	match arrow_type:
		GameState.ArrowType.MADEIRA:
			arrow_label.text = "[1] Flecha: Madeira"
			arrow_label.modulate = Color(0.95, 0.85, 0.55)
		GameState.ArrowType.IGNEA:
			arrow_label.text = "[2] Flecha: Ígnea (-15 MP)"
			arrow_label.modulate = Color(1.0, 0.55, 0.25)
		GameState.ArrowType.CRISTAL:
			arrow_label.text = "[3] Flecha: Cristal (-20 MP)"
			arrow_label.modulate = Color(0.45, 0.92, 1.0)


func _refresh_floor(new_floor: int, floor_name: String, topic: String) -> void:
	floor_label.text = "Andar %d/5: %s" % [new_floor, floor_name]
	floor_label.tooltip_text = topic


func _refresh_seals(floor_solved: int, floor_required: int, total_solved: int) -> void:
	var meta: Dictionary = MathEngine.get_current_floor_meta()
	seal_label.text = "%s | Selos: %d/%d (Total: %d/12)" % [meta["topic"], floor_solved, floor_required, total_solved]


func _on_prompt_changed(is_visible: bool, prompt_text: String) -> void:
	prompt_label.visible = is_visible
	prompt_label.text = prompt_text


func _on_toast_requested(message: String, color: Color) -> void:
	if _ending_shown:
		return
	toast_label.text = message
	toast_label.modulate = color
	toast_label.visible = true
	_toast_timer = 3.6


func _on_game_won() -> void:
	if _ending_shown:
		return
	_ending_is_victory = true
	end_kicker.text = "CRÔNICAS DA FORTALEZA · EPÍLOGO"
	end_title.text = "OS 12 SELOS FORAM RESTAURADOS"
	end_title.modulate = Color(1.0, 0.86, 0.38, 1.0)
	end_desc.text = "Quando o último selo se acendeu, a corrupção se desfez pelas cinco camadas da Fortaleza. As portas antigas se abriram, as tochas voltaram a arder e o silêncio tomou o lugar dos sussurros.\n\nKael cumpriu sua promessa: não conquistou a Fortaleza pela força, mas pelo conhecimento, pela coragem e pela perseverança."
	end_credit.text = "KAEL, GUARDIÃO DOS SELOS\nA luz da Fortaleza permanece acesa."
	_show_ending()


func _on_game_over() -> void:
	if _ending_shown:
		return
	_ending_is_victory = false
	end_kicker.text = "CRÔNICAS DA FORTALEZA · FIM DE JORNADA"
	end_title.text = "KAEL FOI VENCIDO"
	end_title.modulate = Color(0.98, 0.43, 0.40, 1.0)
	match GameState.game_over_reason:
		"time":
			end_desc.text = "O tempo concedido pela magia da Fortaleza se esgotou. Kael ainda tinha enigmas para resolver, mas a passagem se fechou antes da última resposta.\n\nUma nova tentativa, com estratégia e calma, pode mudar o destino da Fortaleza."
		"instability":
			end_desc.text = "Seis respostas incorretas elevaram a instabilidade arcana ao limite. A masmorra reagiu e interrompeu a jornada de Kael.\n\nUma nova tentativa, com estratégia e atenção aos conceitos, pode mudar o destino da Fortaleza."
		"hearts":
			end_desc.text = "As criaturas da Fortaleza venceram a defesa de Kael e esgotaram seus corações. Os Selos ainda aguardam um guardião capaz de resolver os enigmas.\n\nRecomece a campanha, explore com cuidado e use as explicações para aprender com cada tentativa."
		_:
			end_desc.text = "A instabilidade arcana envolveu a masmorra e interrompeu a jornada de Kael. Ainda existem selos por restaurar, salas por explorar e respostas esperando para serem descobertas.\n\nA Fortaleza não foi esquecida. Uma nova tentativa pode mudar seu destino."
	end_credit.text = "A JORNADA NÃO PRECISA TERMINAR AQUI."
	_show_ending()


func _show_ending() -> void:
	_ending_shown = true
	prompt_label.visible = false
	toast_label.visible = false
	ending_backdrop.visible = true
	ending_shade.visible = true
	end_panel.visible = true
	end_panel.z_index = 100
	end_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	floor_minimap.visible = false
	restart_btn.disabled = false
	menu_btn.disabled = false
	quit_btn.disabled = false

	var current_floor: int = clampi(MathEngine.current_floor, 1, 5)
	var completed_seals: int = clampi(MathEngine.total_solved, 0, 12)
	var result_text: String = "CAMPANHA CONCLUÍDA" if _ending_is_victory else "PROGRESSO ALCANÇADO"
	var elapsed: int = int(GameState.campaign_elapsed_seconds)
	var elapsed_text: String = "%02d:%02d" % [int(elapsed / 60), elapsed % 60]
	end_stats.text = "%s   •   ANDAR %d/5   •   SELOS %d/12\nOURO: %d   •   CORAÇÕES: %d/%d   •   TEMPO: %s" % [
		result_text,
		current_floor,
		completed_seals,
		GameState.coins,
		GameState.hearts,
		GameState.max_hearts,
		elapsed_text
	]
	restart_btn.text = "Jogar novamente"
	menu_btn.text = "Menu principal"
	quit_btn.text = "Sair"
	# A interface permanece processando mesmo com o mundo pausado.
	get_tree().paused = true
	call_deferred("_focus_ending_button")


func _focus_ending_button() -> void:
	if _ending_shown and is_instance_valid(restart_btn):
		restart_btn.grab_focus()


func _on_restart_pressed() -> void:
	AudioManager.play_sfx("select")
	get_tree().paused = false
	var reload_error: int = get_tree().reload_current_scene()
	if reload_error != OK:
		push_error("Não foi possível reiniciar a campanha.")


func _on_menu_pressed() -> void:
	AudioManager.play_sfx("select")
	get_tree().paused = false
	var change_error: int = get_tree().change_scene_to_file(MAIN_MENU_PATH)
	if change_error != OK:
		push_error("Não foi possível voltar ao menu principal.")


func _on_quit_pressed() -> void:
	AudioManager.play_sfx("select")
	get_tree().quit()


func _enter_tree() -> void:
	var minimap := FloorMinimap.new()
	minimap.name = "FloorMinimap"
	add_child(minimap)
