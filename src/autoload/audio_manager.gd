extends Node
## Música e efeitos sonoros originais da Fortaleza dos Selos.
## Mantém o áudio ativo durante as telas de pergunta e encerramento.

const MUSIC_STREAM: AudioStream = preload("res://assets/audio/fortaleza_theme.ogg")
const SFX_STREAMS: Dictionary = {
	"question": preload("res://assets/audio/sfx_question.ogg"),
	"correct": preload("res://assets/audio/sfx_correct.ogg"),
	"wrong": preload("res://assets/audio/sfx_wrong.ogg"),
	"door": preload("res://assets/audio/sfx_door.ogg"),
	"victory": preload("res://assets/audio/sfx_victory.ogg"),
	"defeat": preload("res://assets/audio/sfx_defeat.ogg"),
	"select": preload("res://assets/audio/sfx_select.ogg")
}

const SFX_POOL_SIZE: int = 4

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _next_sfx_player: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player.stream = MUSIC_STREAM
	_music_player.volume_db = -18.0
	_music_player.finished.connect(_restart_music)
	add_child(_music_player)
	_music_player.play()

	for index in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % index
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		player.volume_db = -7.0
		add_child(player)
		_sfx_players.append(player)

	EventBus.question_requested.connect(_on_question_requested)
	EventBus.question_answered.connect(_on_question_answered)
	EventBus.horde_cleared.connect(_on_horde_cleared)
	EventBus.floor_changed.connect(_on_floor_changed)
	EventBus.game_won.connect(_on_game_won)
	EventBus.game_over.connect(_on_game_over)


func _restart_music() -> void:
	if is_instance_valid(_music_player) and not _music_player.playing:
		_music_player.play()


func play_sfx(sfx_name: String) -> void:
	if not SFX_STREAMS.has(sfx_name) or _sfx_players.is_empty():
		return
	var player: AudioStreamPlayer = _sfx_players[_next_sfx_player]
	_next_sfx_player = (_next_sfx_player + 1) % _sfx_players.size()
	player.stream = SFX_STREAMS[sfx_name] as AudioStream
	player.play()


func _on_question_requested(_question: Dictionary, _room_id: String) -> void:
	play_sfx("question")


func _on_question_answered(correct: bool, _question: Dictionary, _room_id: String) -> void:
	play_sfx("correct" if correct else "wrong")


func _on_horde_cleared() -> void:
	play_sfx("door")


func _on_floor_changed(new_floor: int, _floor_name: String, _topic: String) -> void:
	if new_floor > 1:
		play_sfx("door")


func _on_game_won() -> void:
	play_sfx("victory")


func _on_game_over() -> void:
	play_sfx("defeat")
