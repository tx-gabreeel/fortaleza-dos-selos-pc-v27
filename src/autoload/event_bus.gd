extends Node
## Barramento global de sinais para desacoplar gameplay, matemática, salas/andares e interface.

signal player_stats_changed
signal arrow_type_changed(arrow_type: int)
signal charge_progress_changed(ratio: float)

signal question_requested(question_data: Dictionary, room_id: String)
signal question_answered(correct: bool, question_data: Dictionary, room_id: String)

signal blessings_changed(active_blessings: Array)

signal horde_triggered(difficulty_score: float, enemy_count: int)
signal horde_cleared
signal room_lock_changed(locked: bool)

signal floor_changed(new_floor: int, floor_name: String, topic: String)
signal seal_progress_changed(floor_solved: int, floor_required: int, total_solved: int)
signal floor_map_updated(rooms_data: Dictionary, current_coord: Vector2i, stairs_unlocked: bool, floor_num: int)
signal game_won
signal game_over

signal interact_prompt_changed(visible: bool, text: String)
signal toast_requested(message: String, color: Color)

