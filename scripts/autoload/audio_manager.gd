extends Node
## 音效管理器
## 負責背景音樂和音效播放

@onready var bgm_player = AudioStreamPlayer.new()
@onready var sfx_player = AudioStreamPlayer.new()

# 音效庫
var sfx_library = {
	"move": "res://assets/audio/sfx/move.ogg",
	"rotate": "res://assets/audio/sfx/rotate.ogg",
	"land": "res://assets/audio/sfx/land.ogg",
	"clear_line": "res://assets/audio/sfx/clear_line.ogg",
	"combo": "res://assets/audio/sfx/combo.ogg",
	"game_over": "res://assets/audio/sfx/game_over.ogg"
}

var music_enabled: bool = true
var sfx_enabled: bool = true


func _ready():
	# 創建音訊播放器
	add_child(bgm_player)
	add_child(sfx_player)

	# 設定音訊匯流排
	bgm_player.bus = "Music"
	sfx_player.bus = "SFX"

	# BGM 循環播放
	bgm_player.finished.connect(_on_bgm_finished)

	print("AudioManager 已初始化")


func play_bgm(music_path: String):
	"""播放背景音樂"""
	if not music_enabled:
		return

	# 檢查文件是否存在
	if not FileAccess.file_exists(music_path):
		print("背景音樂文件不存在: ", music_path)
		return

	var stream = load(music_path)
	if stream:
		bgm_player.stream = stream
		bgm_player.play()


func stop_bgm():
	"""停止背景音樂"""
	bgm_player.stop()


func pause_bgm():
	"""暫停背景音樂"""
	bgm_player.stream_paused = true


func resume_bgm():
	"""繼續背景音樂"""
	bgm_player.stream_paused = false


func play_sfx(sfx_name: String):
	"""播放音效"""
	if not sfx_enabled or sfx_name not in sfx_library:
		return

	var sfx_path = sfx_library[sfx_name]

	# 檢查文件是否存在
	if not FileAccess.file_exists(sfx_path):
		# print("音效文件不存在: ", sfx_path)
		return

	var sfx = load(sfx_path)
	if sfx:
		sfx_player.stream = sfx
		sfx_player.play()


func set_music_volume(volume: float):
	"""設定音樂音量 (0.0 - 1.0)"""
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index("Music"),
		linear_to_db(volume)
	)


func set_sfx_volume(volume: float):
	"""設定音效音量 (0.0 - 1.0)"""
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index("SFX"),
		linear_to_db(volume)
	)


func set_music_enabled(enabled: bool):
	"""開關音樂"""
	music_enabled = enabled
	if not enabled:
		stop_bgm()


func set_sfx_enabled(enabled: bool):
	"""開關音效"""
	sfx_enabled = enabled


func _on_bgm_finished():
	"""BGM 播放完畢後重新播放"""
	if music_enabled and bgm_player.stream:
		bgm_player.play()
