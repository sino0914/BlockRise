extends Node
## 存檔管理器
## 負責最高分和設定的儲存與載入

const SAVE_FILE_PATH = "user://save_data.json"

var high_score: int = 0
var settings = {
	"music_volume": 0.8,
	"sfx_volume": 0.8,
	"music_enabled": true,
	"sfx_enabled": true
}

signal high_score_updated(score: int)


func _ready():
	load_data()
	apply_settings()
	print("SaveManager 已初始化 - 最高分: ", high_score)


func save_data():
	"""儲存遊戲資料"""
	var save_dict = {
		"high_score": high_score,
		"settings": settings
	}

	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_dict, "\t"))
		file.close()
		print("遊戲資料已儲存")
	else:
		print("無法儲存遊戲資料")


func load_data():
	"""載入遊戲資料"""
	if not FileAccess.file_exists(SAVE_FILE_PATH):
		print("存檔文件不存在，使用預設值")
		return

	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()

		var json = JSON.new()
		var parse_result = json.parse(json_string)

		if parse_result == OK:
			var data = json.data
			high_score = data.get("high_score", 0)
			settings = data.get("settings", settings)
			print("遊戲資料已載入")
		else:
			print("JSON 解析失敗")
	else:
		print("無法讀取存檔文件")


func save_high_score(score: int):
	"""儲存最高分"""
	if score > high_score:
		high_score = score
		high_score_updated.emit(high_score)
		save_data()
		print("新最高分: ", high_score)


func get_high_score() -> int:
	"""獲取最高分"""
	return high_score


func apply_settings():
	"""應用設定到各個系統"""
	AudioManager.set_music_volume(settings["music_volume"])
	AudioManager.set_sfx_volume(settings["sfx_volume"])
	AudioManager.set_music_enabled(settings["music_enabled"])
	AudioManager.set_sfx_enabled(settings["sfx_enabled"])


func update_setting(key: String, value):
	"""更新設定"""
	if key in settings:
		settings[key] = value
		apply_settings()
		save_data()


func reset_high_score():
	"""重置最高分（用於測試）"""
	high_score = 0
	high_score_updated.emit(high_score)
	save_data()
