extends Node
## 分數管理器
## 負責分數計算、連擊系統

var current_score: int = 0
var combo_count: int = 0
var total_lines_cleared: int = 0

# 分數規則
const BASE_SCORE_PER_LINE = 100
const COMBO_MULTIPLIER = 0.2  # 每次連擊增加20%

signal score_updated(score: int)
signal combo_updated(combo: int)
signal lines_cleared_updated(lines: int)


func _ready():
	print("ScoreManager 已初始化")


func reset():
	"""重置分數"""
	current_score = 0
	combo_count = 0
	total_lines_cleared = 0
	score_updated.emit(current_score)
	combo_updated.emit(combo_count)
	lines_cleared_updated.emit(total_lines_cleared)


func add_score_for_lines(lines_cleared: int):
	"""根據消除的行數增加分數"""
	if lines_cleared == 0:
		# 沒有消除行，重置連擊
		combo_count = 0
		combo_updated.emit(combo_count)
		return

	# 增加連擊計數
	combo_count += 1

	# 計算基礎分數
	var base_score = BASE_SCORE_PER_LINE * lines_cleared

	# 多行消除獎勵
	var line_bonus = 1.0
	match lines_cleared:
		1:
			line_bonus = 1.0
		2:
			line_bonus = 2.5
		3:
			line_bonus = 5.0
		4:
			line_bonus = 10.0
		_:
			line_bonus = 10.0 + (lines_cleared - 4) * 5.0  # 超過4行的額外獎勵

	# 連擊獎勵
	var combo_bonus = 1.0 + (combo_count - 1) * COMBO_MULTIPLIER

	# 計算最終分數
	var final_score = int(base_score * line_bonus * combo_bonus)
	current_score += final_score

	# 更新總消除行數
	total_lines_cleared += lines_cleared

	# 發送信號
	score_updated.emit(current_score)
	combo_updated.emit(combo_count)
	lines_cleared_updated.emit(total_lines_cleared)

	# 更新 GameManager 的分數
	GameManager.current_score = current_score

	# 播放音效
	if combo_count > 1:
		AudioManager.play_sfx("combo")
	else:
		AudioManager.play_sfx("clear_line")

	print("消除 %d 行，獲得 %d 分（連擊x%d）" % [lines_cleared, final_score, combo_count])


func get_current_score() -> int:
	"""獲取當前分數"""
	return current_score


func get_combo_count() -> int:
	"""獲取連擊數"""
	return combo_count


func get_total_lines_cleared() -> int:
	"""獲取總消除行數"""
	return total_lines_cleared
