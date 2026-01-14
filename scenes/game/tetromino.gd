extends Node2D
## 俄羅斯方塊類別
## 定義7種方塊形狀及其旋轉狀態

enum TetrominoType { I = 1, O, T, S, Z, J, L }

var tetromino_type: int = TetrominoType.I
var current_rotation: int = 0  # 0-3
var cell_size: int = 32  # 每個格子的像素大小

# 7種俄羅斯方塊的形狀定義（相對座標）
const SHAPES = {
	TetrominoType.I: [
		[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)],  # 水平
		[Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2), Vector2i(2, 3)],  # 垂直
		[Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)],
		[Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2), Vector2i(1, 3)]
	],
	TetrominoType.O: [
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	],
	TetrominoType.T: [
		[Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)],
		[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)],
		[Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2)]
	],
	TetrominoType.S: [
		[Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)],
		[Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2)],
		[Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2)],
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2)]
	],
	TetrominoType.Z: [
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(2, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)],
		[Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 2)],
		[Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2)]
	],
	TetrominoType.J: [
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(1, 2)],
		[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2)],
		[Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(1, 2)]
	],
	TetrominoType.L: [
		[Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 2)],
		[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2)]
	]
}

# 方塊顏色
const COLORS = {
	TetrominoType.I: Color.CYAN,
	TetrominoType.O: Color.YELLOW,
	TetrominoType.T: Color.PURPLE,
	TetrominoType.S: Color.GREEN,
	TetrominoType.Z: Color.RED,
	TetrominoType.J: Color.BLUE,
	TetrominoType.L: Color.ORANGE
}


func setup(type: int):
	"""設定方塊類型並創建視覺元素"""
	tetromino_type = type
	current_rotation = 0
	create_visual_blocks()


func create_visual_blocks():
	"""創建方塊的視覺元素"""
	# 清除舊的子節點
	for child in get_children():
		child.queue_free()

	# 獲取當前形狀
	var shape = SHAPES[tetromino_type][current_rotation]

	# 為每個格子創建一個 ColorRect
	for cell in shape:
		var rect = ColorRect.new()
		rect.size = Vector2(cell_size - 2, cell_size - 2)  # 留2px間隙
		rect.position = Vector2(cell.x * cell_size + 1, cell.y * cell_size + 1)
		rect.color = COLORS[tetromino_type]
		add_child(rect)


func get_shape() -> Array:
	"""獲取當前旋轉狀態的形狀"""
	return SHAPES[tetromino_type][current_rotation]


func rotate_shape() -> Array:
	"""獲取旋轉後的形狀（不實際旋轉）"""
	var next_rotation = (current_rotation + 1) % 4
	return SHAPES[tetromino_type][next_rotation]


func apply_rotation():
	"""實際應用旋轉"""
	current_rotation = (current_rotation + 1) % 4
	create_visual_blocks()


func get_color() -> Color:
	"""獲取方塊顏色"""
	return COLORS[tetromino_type]


func get_type() -> int:
	"""獲取方塊類型"""
	return tetromino_type
