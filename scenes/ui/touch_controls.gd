extends Control
## 觸控控制介面
## 提供左移、右移、旋轉、下落按鈕

signal move_left
signal move_right
signal rotate
signal fast_drop
signal hard_drop

# 按鈕引用（在場景中連接）
@onready var btn_left = $MarginContainer/HBoxContainer/BtnLeft if has_node("MarginContainer/HBoxContainer/BtnLeft") else null
@onready var btn_right = $MarginContainer/HBoxContainer/BtnRight if has_node("MarginContainer/HBoxContainer/BtnRight") else null
@onready var btn_rotate = $MarginContainer/HBoxContainer/BtnRotate if has_node("MarginContainer/HBoxContainer/BtnRotate") else null
@onready var btn_down = $MarginContainer/HBoxContainer/BtnDown if has_node("MarginContainer/HBoxContainer/BtnDown") else null

# 滑動檢測
var swipe_start_pos: Vector2 = Vector2.ZERO
var is_swiping: bool = false
const SWIPE_THRESHOLD = 100.0

# 重複輸入計時
var left_timer: float = 0.0
var right_timer: float = 0.0
var down_timer: float = 0.0
const REPEAT_DELAY = 0.15  # 連續輸入延遲


func _ready():
	# 連接按鈕信號（如果按鈕存在）
	if btn_left:
		btn_left.button_down.connect(_on_btn_left_down)
		btn_left.button_up.connect(_on_btn_left_up)

	if btn_right:
		btn_right.button_down.connect(_on_btn_right_down)
		btn_right.button_up.connect(_on_btn_right_up)

	if btn_rotate:
		btn_rotate.pressed.connect(_on_btn_rotate_pressed)

	if btn_down:
		btn_down.button_down.connect(_on_btn_down_down)
		btn_down.button_up.connect(_on_btn_down_up)


var left_pressed: bool = false
var right_pressed: bool = false
var down_pressed: bool = false


func _process(delta):
	# 連續輸入處理
	if left_pressed:
		left_timer += delta
		if left_timer >= REPEAT_DELAY:
			left_timer = 0.0
			move_left.emit()

	if right_pressed:
		right_timer += delta
		if right_timer >= REPEAT_DELAY:
			right_timer = 0.0
			move_right.emit()

	if down_pressed:
		down_timer += delta
		if down_timer >= REPEAT_DELAY / 2:  # 下落更快
			down_timer = 0.0
			fast_drop.emit()


func _on_btn_left_down():
	"""左移按鈕按下"""
	left_pressed = true
	left_timer = 0.0
	move_left.emit()


func _on_btn_left_up():
	"""左移按鈕放開"""
	left_pressed = false


func _on_btn_right_down():
	"""右移按鈕按下"""
	right_pressed = true
	right_timer = 0.0
	move_right.emit()


func _on_btn_right_up():
	"""右移按鈕放開"""
	right_pressed = false


func _on_btn_rotate_pressed():
	"""旋轉按鈕按下"""
	rotate.emit()


func _on_btn_down_down():
	"""下落按鈕按下"""
	down_pressed = true
	down_timer = 0.0
	fast_drop.emit()


func _on_btn_down_up():
	"""下落按鈕放開"""
	down_pressed = false


# 滑動手勢支援（可選）
func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			swipe_start_pos = event.position
			is_swiping = true
		else:
			if is_swiping:
				var swipe_vector = event.position - swipe_start_pos
				handle_swipe(swipe_vector)
			is_swiping = false


func handle_swipe(swipe_vector: Vector2):
	"""處理滑動手勢"""
	if swipe_vector.length() < SWIPE_THRESHOLD:
		# 短距離滑動，視為點擊旋轉
		rotate.emit()
		return

	# 判斷滑動方向
	if abs(swipe_vector.x) > abs(swipe_vector.y):
		# 橫向滑動
		if swipe_vector.x > 0:
			move_right.emit()
		else:
			move_left.emit()
	else:
		# 縱向滑動
		if swipe_vector.y > 0:
			# 向下滑動：硬降
			hard_drop.emit()
