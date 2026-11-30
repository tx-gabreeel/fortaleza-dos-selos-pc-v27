extends Control
## Menu principal da Fortaleza dos Selos.

const GAME_SCENE_PATH: String = "res://src/scenes/dungeon_room.tscn"

@onready var start_button: Button = $CenterContainer/MenuVBox/IniciarJogoButton
@onready var quit_button: Button = $CenterContainer/MenuVBox/SairButton


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)


func _on_start_pressed() -> void:
	AudioManager.play_sfx("select")
	var change_error: int = get_tree().change_scene_to_file(GAME_SCENE_PATH)
	if change_error != OK:
		push_error("Não foi possível abrir a cena do jogo: %s" % GAME_SCENE_PATH)


func _on_quit_pressed() -> void:
	AudioManager.play_sfx("select")
	get_tree().quit()
