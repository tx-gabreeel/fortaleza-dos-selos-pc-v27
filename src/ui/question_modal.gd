extends CanvasLayer
## Pergaminho Interativo de Análise Combinatória: exibe enunciado, 5 alternativas
## (clicáveis ou via teclas 1–5 / A–E) e resolução passo a passo comentada.

const LETTERS: Array[String] = ["A", "B", "C", "D", "E"]

var _answered: bool = false
var _current_q: Dictionary = {}
var _pause_state_before_open: bool = false

@onready var root_panel: PanelContainer = $CenterContainer/ScrollPanel
@onready var topic_label: Label = $CenterContainer/ScrollPanel/Margin/VBox/TopicLabel
@onready var question_label: RichTextLabel = $CenterContainer/ScrollPanel/Margin/VBox/QuestionLabel
@onready var options_box: VBoxContainer = $CenterContainer/ScrollPanel/Margin/VBox/OptionsBox
@onready var feedback_label: RichTextLabel = $CenterContainer/ScrollPanel/Margin/VBox/FeedbackLabel
@onready var close_btn: Button = $CenterContainer/ScrollPanel/Margin/VBox/CloseBtn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root_panel.visible = false
	close_btn.pressed.connect(_on_close_pressed)
	EventBus.question_requested.connect(_on_question_requested)
	EventBus.game_over.connect(_on_game_over)


func _unhandled_input(event: InputEvent) -> void:
	if not root_panel.visible:
		return
	if _answered:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
			_on_close_pressed()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var idx: int = -1
		match event.keycode:
			KEY_1, KEY_A:
				idx = 0
			KEY_2, KEY_B:
				idx = 1
			KEY_3, KEY_C:
				idx = 2
			KEY_4, KEY_D:
				idx = 3
			KEY_5, KEY_E:
				idx = 4
		if idx >= 0 and idx < options_box.get_child_count():
			_on_option_selected(idx)


func _on_question_requested(q_data: Dictionary, _room_id: String) -> void:
	_pause_state_before_open = get_tree().paused
	get_tree().paused = true
	_current_q = q_data
	_answered = false
	root_panel.visible = true
	close_btn.visible = false
	feedback_label.visible = false

	topic_label.text = "SELO DE ANÁLISE COMBINATÓRIA — %s" % q_data.get("tema", "")
	question_label.text = q_data.get("enunciado", "")

	for child in options_box.get_children():
		child.queue_free()

	var alts: Array = q_data.get("alternativas", [])
	for i in range(alts.size()):
		var btn := Button.new()
		btn.text = "%s)  %s" % [LETTERS[i], str(alts[i])]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 18)
		btn.pressed.connect(_on_option_selected.bind(i))
		options_box.add_child(btn)


func _on_option_selected(idx: int) -> void:
	if _answered:
		return
	_answered = true

	var correct_idx: int = int(_current_q.get("correta", -1))
	var is_correct: bool = MathEngine.submit_answer(idx)

	# A sexta resposta incorreta pode encerrar a campanha durante submit_answer().
	# Nesse caso, o modal já foi fechado pelo sinal game_over e não deve reabrir feedback.
	if GameState.run_finished:
		_current_q.clear()
		return

	var buttons := options_box.get_children()
	for i in range(buttons.size()):
		var b := buttons[i] as Button
		b.disabled = true
		if i == correct_idx:
			b.modulate = Color(0.4, 1.0, 0.55)
		elif i == idx and not is_correct:
			b.modulate = Color(1.0, 0.4, 0.4)

	var status_bb: String = "[color=#4ade80][b]SELO PURIFICADO![/b][/color]" if is_correct else "[color=#f472b6][b]SELO INSTÁVEL! PREPARE-SE PARA A HORDA![/b][/color]"

	var resolucao: String = _current_q.get("resolucao", "")
	feedback_label.text = "%s\n[color=#e2e8f0]Resolução: %s[/color]" % [status_bb, resolucao]
	feedback_label.visible = true
	close_btn.visible = true
	close_btn.grab_focus()


func _on_close_pressed() -> void:
	root_panel.visible = false
	if GameState.run_finished:
		get_tree().paused = true
		return
	get_tree().paused = _pause_state_before_open


func _on_game_over() -> void:
	root_panel.visible = false
	_answered = true
	_current_q.clear()
	# O HUD centraliza a pausa e mantém a tela final interativa.
