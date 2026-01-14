extends Node2D
## 遊戲板核心邏輯
## 管理20x40網格、方塊移動、碰撞檢測、行消除和重力下落

const BOARD_WIDTH = 20
const BOARD_HEIGHT = 40
const CELL_SIZE = 32  # 每個格子的像素大小

# 遊戲板數據：0=空，1-7=不同顏色的方塊
var board_data: Array = []

# 當前下落的方塊
var current_tetromino: Node2D = null
var next_tetromino_type: int = 0

# 方塊位置（網格座標）
var tetromino_position: Vector2i = Vector2i(0, 0)

# 移動計時器
var fall_timer: float = 0.0
var fall_speed: float = 1.0  # 每秒下落速度（格/秒）

# 子節點容器
var block_container: Node2D
var current_tetromino_container: Node2D

# 遊戲狀態
var game_active: bool = false

signal game_over_signal


func _ready():
	# 創建容器節點
	block_container = Node2D.new()
	block_container.name = "BlockContainer"
	add_child(block_container)

	current_tetromino_container = Node2D.new()
	current_tetromino_container.name = "CurrentTetrominoContainer"
	add_child(current_tetromino_container)

	initialize_board()
	spawn_new_tetromino()
	game_active = true


func initialize_board():
	"""初始化遊戲板數據"""
	board_data.clear()
	for y in range(BOARD_HEIGHT):
		var row = []
		row.resize(BOARD_WIDTH)
		row.fill(0)
		board_data.append(row)


func _process(delta):
	if not game_active or GameManager.current_state != GameManager.GameState.PLAYING:
		return

	# 自動下落
	fall_timer += delta
	var current_fall_interval = 1.0 / fall_speed

	if fall_timer >= current_fall_interval:
		fall_timer = 0.0
		if not move_tetromino_down():
			# 無法繼續下落，重置計時器
			fall_timer = 0.0


func spawn_new_tetromino():
	"""生成新的俄羅斯方塊"""
	var tetromino_scene = load("res://scenes/game/tetromino.tscn")
	current_tetromino = tetromino_scene.instantiate()

	# 隨機選擇方塊類型
	if next_tetromino_type == 0:
		next_tetromino_type = randi() % 7 + 1

	current_tetromino.setup(next_tetromino_type)
	next_tetromino_type = randi() % 7 + 1

	# 初始位置：頂部中央
	tetromino_position = Vector2i(BOARD_WIDTH / 2 - 2, 0)

	# 檢查遊戲是否結束
	if check_collision(tetromino_position, current_tetromino.get_shape()):
		trigger_game_over()
		return

	current_tetromino_container.add_child(current_tetromino)
	update_tetromino_visual_position()


func move_tetromino_down() -> bool:
	"""向下移動方塊"""
	if not current_tetromino:
		return false

	var new_pos = tetromino_position + Vector2i(0, 1)

	if check_collision(new_pos, current_tetromino.get_shape()):
		# 碰撞：固定方塊到遊戲板
		lock_tetromino()
		return false

	tetromino_position = new_pos
	update_tetromino_visual_position()
	return true


func move_tetromino(direction: Vector2i) -> bool:
	"""移動方塊（左右）"""
	if not current_tetromino:
		return false

	var new_pos = tetromino_position + direction

	if check_collision(new_pos, current_tetromino.get_shape()):
		return false

	tetromino_position = new_pos
	update_tetromino_visual_position()
	AudioManager.play_sfx("move")
	return true


func rotate_tetromino():
	"""旋轉方塊"""
	if not current_tetromino:
		return

	var rotated_shape = current_tetromino.rotate_shape()

	# 嘗試旋轉
	if not check_collision(tetromino_position, rotated_shape):
		current_tetromino.apply_rotation()
		update_tetromino_visual_position()
		AudioManager.play_sfx("rotate")
		return

	# 牆壁踢回（Wall Kick）
	var kick_offsets = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -1)]
	for kick_offset in kick_offsets:
		if not check_collision(tetromino_position + kick_offset, rotated_shape):
			tetromino_position += kick_offset
			current_tetromino.apply_rotation()
			update_tetromino_visual_position()
			AudioManager.play_sfx("rotate")
			return


func hard_drop():
	"""硬降（瞬間落到底部）"""
	if not current_tetromino:
		return

	while move_tetromino_down():
		pass


func check_collision(pos: Vector2i, shape: Array) -> bool:
	"""檢查碰撞"""
	for cell in shape:
		var board_x = pos.x + cell.x
		var board_y = pos.y + cell.y

		# 邊界檢查
		if board_x < 0 or board_x >= BOARD_WIDTH:
			return true
		if board_y >= BOARD_HEIGHT:
			return true
		if board_y < 0:
			continue

		# 與已有方塊碰撞
		if board_data[board_y][board_x] != 0:
			return true

	return false


func lock_tetromino():
	"""將方塊固定到遊戲板"""
	if not current_tetromino:
		return

	var shape = current_tetromino.get_shape()
	var color_id = current_tetromino.get_type()

	# 將方塊數據寫入遊戲板
	for cell in shape:
		var board_x = tetromino_position.x + cell.x
		var board_y = tetromino_position.y + cell.y

		if board_y >= 0 and board_y < BOARD_HEIGHT and board_x >= 0 and board_x < BOARD_WIDTH:
			board_data[board_y][board_x] = color_id

			# 創建視覺方塊
			create_locked_block(Vector2i(board_x, board_y), color_id)

	# 移除當前方塊
	current_tetromino.queue_free()
	current_tetromino = null

	AudioManager.play_sfx("land")

	# 檢查並消除完整行
	check_and_clear_lines()

	# 生成新方塊
	spawn_new_tetromino()


func create_locked_block(grid_pos: Vector2i, color_id: int):
	"""創建已固定的方塊視覺元素"""
	var block_scene = load("res://scenes/game/block.tscn")
	var block = block_scene.instantiate()
	block.setup(color_id)
	block.grid_position = grid_pos
	block.position = Vector2(grid_pos.x * CELL_SIZE, grid_pos.y * CELL_SIZE)
	block_container.add_child(block)


func check_and_clear_lines():
	"""檢查並消除完整行"""
	var cleared_lines = []

	# 從下往上檢查
	for y in range(BOARD_HEIGHT - 1, -1, -1):
		var is_full = true
		for x in range(BOARD_WIDTH):
			if board_data[y][x] == 0:
				is_full = false
				break

		if is_full:
			cleared_lines.append(y)

	if cleared_lines.is_empty():
		# 沒有消除行，重置連擊
		ScoreManager.add_score_for_lines(0)
		return

	# 消除行
	clear_lines(cleared_lines)

	# 應用重力物理（關鍵算法）
	apply_block_physics(cleared_lines)

	# 計算分數
	ScoreManager.add_score_for_lines(cleared_lines.size())


func clear_lines(lines: Array):
	"""清除指定的行"""
	# 清除遊戲板數據
	for y in lines:
		for x in range(BOARD_WIDTH):
			board_data[y][x] = 0

	# 清除視覺方塊
	for child in block_container.get_children():
		if child.grid_position.y in lines:
			child.queue_free()


func apply_block_physics(cleared_lines: Array):
	"""
	應用重力下落算法
	僅消除行上方的方塊會下落，下方方塊保持不動
	"""
	# 對每一列進行處理
	for x in range(BOARD_WIDTH):
		# 找出該列中最下面的被消除行
		var lowest_cleared = -1
		for y in cleared_lines:
			if lowest_cleared == -1 or y > lowest_cleared:
				lowest_cleared = y

		if lowest_cleared == -1:
			continue

		# 收集該列中「消除行上方」的所有方塊
		var blocks_above = []
		for y in range(0, lowest_cleared):
			if board_data[y][x] != 0:
				blocks_above.append(board_data[y][x])
				board_data[y][x] = 0

		if blocks_above.is_empty():
			continue

		# 找出下落的目標位置（最近的支撐點）
		var support_y = BOARD_HEIGHT - 1  # 預設為底部
		for y in range(lowest_cleared, BOARD_HEIGHT):
			if board_data[y][x] != 0:
				support_y = y - 1  # 找到支撐點
				break

		# 從支撐點往上填充方塊
		for block_color in range(blocks_above.size() - 1, -1, -1):
			board_data[support_y][x] = blocks_above[block_color]
			support_y -= 1

	# 更新視覺方塊（重建所有方塊）
	rebuild_visual_blocks()


func rebuild_visual_blocks():
	"""重建所有視覺方塊"""
	# 清除所有舊方塊
	for child in block_container.get_children():
		child.queue_free()

	# 根據 board_data 重新創建方塊
	for y in range(BOARD_HEIGHT):
		for x in range(BOARD_WIDTH):
			if board_data[y][x] != 0:
				create_locked_block(Vector2i(x, y), board_data[y][x])


func raise_level(rows: int):
	"""關卡上升（由 LevelRiser 呼叫）"""
	# 檢查頂部是否會溢出
	for y in range(rows):
		for x in range(BOARD_WIDTH):
			if board_data[y][x] != 0:
				trigger_game_over()
				return

	# 向上移動數據
	var new_board = []
	for y in range(rows, BOARD_HEIGHT):
		new_board.append(board_data[y].duplicate())

	# 底部添加空行
	for i in range(rows):
		var empty_row = []
		empty_row.resize(BOARD_WIDTH)
		empty_row.fill(0)
		new_board.append(empty_row)

	board_data = new_board

	# 重建視覺方塊
	rebuild_visual_blocks()


func update_tetromino_visual_position():
	"""更新當前方塊的視覺位置"""
	if current_tetromino:
		current_tetromino.position = Vector2(
			tetromino_position.x * CELL_SIZE,
			tetromino_position.y * CELL_SIZE
		)


func trigger_game_over():
	"""觸發遊戲結束"""
	game_active = false
	AudioManager.play_sfx("game_over")
	game_over_signal.emit()
	GameManager.game_over()
