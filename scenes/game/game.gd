extends Node2D
## 遊戲主場景
## 負責初始化和連接各個組件

@onready var game_board = $GameBoard
@onready var touch_controls = $TouchControls
@onready var level_riser = $LevelRiser
@onready var hud = $HUD


func _ready():
	# 重置分數管理器
	ScoreManager.reset()

	# 設定 LevelRiser 的遊戲板引用
	level_riser.set_game_board(game_board)
	level_riser.reset()

	# 連接觸控控制信號到遊戲板
	touch_controls.move_left.connect(_on_move_left)
	touch_controls.move_right.connect(_on_move_right)
	touch_controls.rotate.connect(_on_rotate)
	touch_controls.fast_drop.connect(_on_fast_drop)
	touch_controls.hard_drop.connect(_on_hard_drop)

	# 連接遊戲結束信號
	game_board.game_over_signal.connect(_on_game_over)

	print("遊戲場景初始化完成")


func _on_move_left():
	"""左移"""
	game_board.move_tetromino(Vector2i(-1, 0))


func _on_move_right():
	"""右移"""
	game_board.move_tetromino(Vector2i(1, 0))


func _on_rotate():
	"""旋轉"""
	game_board.rotate_tetromino()


func _on_fast_drop():
	"""快速下落"""
	game_board.move_tetromino_down()


func _on_hard_drop():
	"""硬降（瞬間落到底部）"""
	game_board.hard_drop()


func _on_game_over():
	"""遊戲結束"""
	print("遊戲結束！最終分數: ", ScoreManager.get_current_score())
	# 這裡可以顯示遊戲結束畫面
	# 暫時先返回主選單
	await get_tree().create_timer(2.0).timeout
	GameManager.return_to_menu()
