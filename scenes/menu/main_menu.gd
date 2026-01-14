extends Control
## 主選單場景

@onready var btn_start = $VBoxContainer/BtnStart
@onready var btn_high_score = $VBoxContainer/BtnHighScore
@onready var btn_exit = $VBoxContainer/BtnExit


func _ready():
	# 連接按鈕信號
	btn_start.pressed.connect(_on_start_pressed)
	btn_high_score.pressed.connect(_on_high_score_pressed)
	btn_exit.pressed.connect(_on_exit_pressed)

	# 更新最高分顯示
	update_high_score()


func update_high_score():
	"""更新最高分顯示"""
	var high_score = SaveManager.get_high_score()
	btn_high_score.text = "最高分: %d" % high_score


func _on_start_pressed():
	"""開始遊戲按鈕"""
	print("開始遊戲")
	GameManager.start_game()


func _on_high_score_pressed():
	"""最高分按鈕"""
	# 顯示最高分詳情（暫時只是刷新顯示）
	update_high_score()


func _on_exit_pressed():
	"""退出按鈕"""
	print("退出遊戲")
	get_tree().quit()
