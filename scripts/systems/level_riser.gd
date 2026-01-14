extends Node
## 關卡上升系統
## 負責控制遊戲板的上升速度和計時

# 上升速度參數
var initial_rise_interval: float = 10.0  # 初始10秒上升一格
var min_rise_interval: float = 5.0       # 最快5秒上升一格
var acceleration_rate: float = 0.1       # 每分鐘加速0.1秒

# 當前狀態
var current_rise_interval: float = 10.0
var rise_timer: float = 0.0
var game_time: float = 0.0

# 是否啟用上升
var rising_enabled: bool = true

# 遊戲板引用
var game_board: Node2D = null

signal level_rising(offset: int)
signal rise_speed_changed(new_interval: float)


func _ready():
	reset()


func reset():
	"""重置上升系統"""
	current_rise_interval = initial_rise_interval
	rise_timer = 0.0
	game_time = 0.0


func _process(delta):
	if not rising_enabled or GameManager.current_state != GameManager.GameState.PLAYING:
		return

	if not game_board:
		return

	game_time += delta
	rise_timer += delta

	# 更新上升間隔（隨時間加速）
	var time_minutes = game_time / 60.0
	var new_interval = max(
		min_rise_interval,
		initial_rise_interval - (time_minutes * acceleration_rate)
	)

	if new_interval != current_rise_interval:
		current_rise_interval = new_interval
		rise_speed_changed.emit(current_rise_interval)

	# 檢查是否該上升
	if rise_timer >= current_rise_interval:
		rise_timer = 0.0
		trigger_level_rise()


func trigger_level_rise():
	"""觸發關卡上升"""
	if game_board and game_board.has_method("raise_level"):
		game_board.raise_level(1)  # 上升1格
		level_rising.emit(1)
		print("關卡上升！當前上升間隔: %.1f 秒" % current_rise_interval)


func set_game_board(board: Node2D):
	"""設定遊戲板引用"""
	game_board = board


func set_enabled(enabled: bool):
	"""啟用/禁用上升功能"""
	rising_enabled = enabled


func get_current_interval() -> float:
	"""獲取當前上升間隔"""
	return current_rise_interval


func get_time_until_next_rise() -> float:
	"""獲取距離下次上升的時間"""
	return current_rise_interval - rise_timer


func get_game_time() -> float:
	"""獲取遊戲總時間"""
	return game_time
