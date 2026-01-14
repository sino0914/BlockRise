extends CanvasLayer
## 遊戲 HUD
## 顯示分數、連擊、時間等信息

# UI 元素引用
@onready var lbl_score = $Panel/VBoxContainer/LblScore if has_node("Panel/VBoxContainer/LblScore") else null
@onready var lbl_combo = $Panel/VBoxContainer/LblCombo if has_node("Panel/VBoxContainer/LblCombo") else null
@onready var lbl_lines = $Panel/VBoxContainer/LblLines if has_node("Panel/VBoxContainer/LblLines") else null
@onready var lbl_time = $Panel/VBoxContainer/LblTime if has_node("Panel/VBoxContainer/LblTime") else null
@onready var lbl_high_score = $Panel/VBoxContainer/LblHighScore if has_node("Panel/VBoxContainer/LblHighScore") else null
@onready var btn_pause = $BtnPause if has_node("BtnPause") else null

# 遊戲時間
var game_time: float = 0.0


func _ready():
	# 連接按鈕
	if btn_pause:
		btn_pause.pressed.connect(_on_pause_pressed)

	# 連接分數管理器信號
	ScoreManager.score_updated.connect(_on_score_updated)
	ScoreManager.combo_updated.connect(_on_combo_updated)
	ScoreManager.lines_cleared_updated.connect(_on_lines_updated)
	SaveManager.high_score_updated.connect(_on_high_score_updated)

	# 初始化顯示
	update_score(0)
	update_combo(0)
	update_lines(0)
	update_high_score(SaveManager.get_high_score())


func _process(delta):
	if GameManager.current_state == GameManager.GameState.PLAYING:
		game_time += delta
		GameManager.survival_time = game_time
		update_time(game_time)


func update_score(score: int):
	"""更新分數顯示"""
	if lbl_score:
		lbl_score.text = "分數: %d" % score


func update_combo(combo: int):
	"""更新連擊顯示"""
	if lbl_combo:
		if combo > 1:
			lbl_combo.text = "連擊: x%d" % combo
			lbl_combo.modulate = Color.YELLOW
		else:
			lbl_combo.text = "連擊: -"
			lbl_combo.modulate = Color.WHITE


func update_lines(lines: int):
	"""更新消除行數顯示"""
	if lbl_lines:
		lbl_lines.text = "消除: %d 行" % lines


func update_time(time: float):
	"""更新時間顯示"""
	if lbl_time:
		var minutes = int(time / 60)
		var seconds = int(time) % 60
		lbl_time.text = "時間: %02d:%02d" % [minutes, seconds]


func update_high_score(score: int):
	"""更新最高分顯示"""
	if lbl_high_score:
		lbl_high_score.text = "最高: %d" % score


func _on_score_updated(score: int):
	"""分數更新回調"""
	update_score(score)


func _on_combo_updated(combo: int):
	"""連擊更新回調"""
	update_combo(combo)


func _on_lines_updated(lines: int):
	"""消除行數更新回調"""
	update_lines(lines)


func _on_high_score_updated(score: int):
	"""最高分更新回調"""
	update_high_score(score)


func _on_pause_pressed():
	"""暫停按鈕按下"""
	GameManager.pause_game()
	# 顯示暫停選單
	# var pause_menu = load("res://scenes/menu/pause_menu.tscn").instantiate()
	# get_tree().root.add_child(pause_menu)


func reset():
	"""重置 HUD"""
	game_time = 0.0
	update_score(0)
	update_combo(0)
	update_lines(0)
	update_time(0.0)
