extends Node
## 遊戲全域管理器
## 負責遊戲狀態管理和場景切換

enum GameState { MENU, PLAYING, PAUSED, GAME_OVER }

var current_state: GameState = GameState.MENU
var current_score: int = 0
var survival_time: float = 0.0

signal state_changed(new_state: GameState)
signal score_changed(new_score: int)


func _ready():
	print("GameManager 已初始化")


func change_scene(scene_path: String):
	"""切換場景"""
	get_tree().change_scene_to_file(scene_path)


func start_game():
	"""開始遊戲"""
	current_score = 0
	survival_time = 0.0
	current_state = GameState.PLAYING
	state_changed.emit(current_state)
	change_scene("res://scenes/game/game.tscn")


func pause_game():
	"""暫停遊戲"""
	current_state = GameState.PAUSED
	get_tree().paused = true
	state_changed.emit(current_state)


func resume_game():
	"""繼續遊戲"""
	current_state = GameState.PLAYING
	get_tree().paused = false
	state_changed.emit(current_state)


func game_over():
	"""遊戲結束"""
	current_state = GameState.GAME_OVER
	state_changed.emit(current_state)
	SaveManager.save_high_score(current_score)


func return_to_menu():
	"""返回主選單"""
	current_state = GameState.MENU
	get_tree().paused = false
	state_changed.emit(current_state)
	change_scene("res://scenes/menu/main_menu.tscn")
