extends CanvasLayer
## Interface reutilizável de pergunta com três alternativas.
## O CanvasLayer continua processando mesmo quando a árvore está pausada.

signal resposta_correta
signal resposta_errada

@onready var background: ColorRect = $DarkBackground
@onready var question_label: RichTextLabel = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/QuestionLabel
@onready var option_buttons: Array[Button] = [
	$CenterContainer/PanelContainer/MarginContainer/VBoxContainer/OptionsContainer/Opcao1 as Button,
	$CenterContainer/PanelContainer/MarginContainer/VBoxContainer/OptionsContainer/Opcao2 as Button,
	$CenterContainer/PanelContainer/MarginContainer/VBoxContainer/OptionsContainer/Opcao3 as Button
]

var _indice_correto: int = -1
var _respondido: bool = false
var _pause_state_before_open: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_set_interface_visible(false)

	for index in range(option_buttons.size()):
		option_buttons[index].pressed.connect(_on_option_pressed.bind(index))


func mostrar_desafio(pergunta: String, opcoes: Array, indice_correto: int) -> void:
	if opcoes.size() != 3:
		push_error("QuizUI espera exatamente três opções.")
		return
	if indice_correto < 0 or indice_correto >= 3:
		push_error("O índice da resposta correta deve ser 0, 1 ou 2.")
		return

	_indice_correto = indice_correto
	_respondido = false
	question_label.text = pergunta

	for index in range(option_buttons.size()):
		option_buttons[index].text = str(opcoes[index])
		option_buttons[index].disabled = false

	if not background.visible:
		_pause_state_before_open = get_tree().paused
	_set_interface_visible(true)
	get_tree().paused = true
	option_buttons[0].grab_focus()


func fechar() -> void:
	if not background.visible:
		return
	_set_interface_visible(false)
	get_tree().paused = _pause_state_before_open
	_indice_correto = -1
	_respondido = false


func _on_option_pressed(indice: int) -> void:
	if _respondido or not background.visible:
		return

	_respondido = true
	var acertou: bool = indice == _indice_correto
	fechar()
	if acertou:
		resposta_correta.emit()
	else:
		resposta_errada.emit()


func _unhandled_input(event: InputEvent) -> void:
	if background.visible and event.is_action_pressed("ui_cancel"):
		fechar()
		get_viewport().set_input_as_handled()


func _set_interface_visible(is_visible: bool) -> void:
	background.visible = is_visible
	$CenterContainer.visible = is_visible
