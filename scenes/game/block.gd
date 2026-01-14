extends ColorRect
## 單個方塊單元
## 用於顯示已經固定在遊戲板上的方塊

var grid_position: Vector2i = Vector2i(0, 0)  # 在網格中的位置
var block_color: Color = Color.WHITE
var color_id: int = 0  # 1-7 對應7種方塊


func setup(color_type: int):
	"""設定方塊顏色"""
	color_id = color_type

	# 對應 Tetromino 的顏色
	match color_type:
		1:  # I
			block_color = Color.CYAN
		2:  # O
			block_color = Color.YELLOW
		3:  # T
			block_color = Color.PURPLE
		4:  # S
			block_color = Color.GREEN
		5:  # Z
			block_color = Color.RED
		6:  # J
			block_color = Color.BLUE
		7:  # L
			block_color = Color.ORANGE
		_:
			block_color = Color.WHITE

	color = block_color
	size = Vector2(30, 30)  # 32px 格子，留 2px 間隙


func set_grid_position(pos: Vector2i, cell_size: int = 32):
	"""設定網格位置並更新實際位置"""
	grid_position = pos
	position = Vector2(pos.x * cell_size + 1, pos.y * cell_size + 1)


func get_grid_position() -> Vector2i:
	"""獲取網格位置"""
	return grid_position
