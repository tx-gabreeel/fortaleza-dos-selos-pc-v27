extends CanvasLayer
class_name BlessingModal
## Modal Roguelike de Seleção de Bênçãos ([1], [2] ou [3] ou clique).

signal blessing_selected(index: int)

@onready var root_panel: PanelContainer = $CenterContainer/PanelContainer
@onready var cards_container: HBoxContainer = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CardsContainer

var _current_choices: Array[Dictionary] = []
var _callback: Callable
var _is_open: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("blessing_choice_ui")
	EventBus.game_over.connect(_on_game_over)
	hide()


func show_choices(blessings: Array[Dictionary], on_selected: Callable = Callable()) -> void:
	if GameState.run_finished:
		return
	_current_choices = blessings
	_callback = on_selected
	_is_open = true
	_rebuild_cards()
	show()
	get_tree().paused = true


func _rebuild_cards() -> void:
	for child in cards_container.get_children():
		child.queue_free()

	for i in range(_current_choices.size()):
		var b: Dictionary = _current_choices[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(225, 165)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_theme_font_size_override("font_size", 16)
		btn.text = "[%d] %s\n\n%s" % [i + 1, b.get("title", ""), b.get("desc", "")]
		var idx: int = i
		btn.pressed.connect(func(): _confirm_selection(idx))
		cards_container.add_child(btn)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1, KEY_KP_1:
				_confirm_selection(0)
				get_viewport().set_input_as_handled()
			KEY_2, KEY_KP_2:
				_confirm_selection(1)
				get_viewport().set_input_as_handled()
			KEY_3, KEY_KP_3:
				_confirm_selection(2)
				get_viewport().set_input_as_handled()


func _confirm_selection(index: int) -> void:
	if not _is_open or index < 0 or index >= _current_choices.size():
		return
	_is_open = false
	hide()
	get_tree().paused = false
	blessing_selected.emit(index)
	if _callback.is_valid():
		_callback.call(index)


func _on_game_over() -> void:
	# Fecha qualquer escolha pendente antes de a tela de derrota assumir o foco.
	_is_open = false
	_current_choices.clear()
	_callback = Callable()
	hide()
