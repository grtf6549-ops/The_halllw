extends Node
## Central settings store for "المنسيّون | THE HOLLOW".
## Persists to user://settings.cfg and exposes bilingual UI strings.
## The main action buttons carry both languages inline (per the design
## mockups); this dictionary drives the labels that follow the toggle.

signal settings_changed
signal language_changed

const SAVE_PATH := "user://settings.cfg"

const STRINGS := {
	"en": {
		"master_volume": "MASTER VOLUME",
		"ambient_volume": "AMBIENT VOLUME",
		"sfx_volume": "SFX VOLUME",
		"quality": "GRAPHICS QUALITY",
		"cinematic_fog": "CINEMATIC FOG",
		"sensitivity": "LOOK SENSITIVITY",
		"invert_y": "INVERT Y-AXIS",
		"language": "LANGUAGE",
		"back": "BACK",
		"select": "SELECT",
		"quit_confirm": "ARE YOU SURE?\nYOU WILL LOSE UNSAVED PROGRESS.",
		"yes_quit": "YES, QUIT",
		"no_cancel": "NO, CANCEL",
		"loading": "LOADING ENVIRONMENT...",
		"under_dev": "THIS MAP IS UNDER DEVELOPMENT",
		"paused": "PAUSED",
		"resume": "RESUME",
		"main_menu": "MAIN MENU",
		"objective_key": "FIND THE EXIT KEY",
		"objective_door": "OPEN THE EXIT DOOR",
		"interact": "INTERACT",
		"locked_door": "The door is locked. Find the key.",
		"got_key": "You picked up the exit key.",
		"door_open": "The heavy door grinds open...",
	},
	"ar": {
		"master_volume": "الصوت الرئيسي",
		"ambient_volume": "صوت الأجواء",
		"sfx_volume": "المؤثرات الصوتية",
		"quality": "جودة الرسوميات",
		"cinematic_fog": "الضباب السينمائي",
		"sensitivity": "حساسية النظر",
		"invert_y": "عكس المحور العمودي",
		"language": "اللغة",
		"back": "رجوع",
		"select": "اختيار",
		"quit_confirm": "هل أنت متأكد؟\nستفقد أي تقدم غير محفوظ.",
		"yes_quit": "نعم، خروج",
		"no_cancel": "لا، إلغاء",
		"loading": "جارٍ تحميل البيئة...",
		"under_dev": "هذه الخريطة قيد التطوير",
		"paused": "إيقاف مؤقت",
		"resume": "استئناف",
		"main_menu": "القائمة الرئيسية",
		"objective_key": "ابحث عن مفتاح المخرج",
		"objective_door": "افتح باب المخرج",
		"interact": "تفاعل",
		"locked_door": "الباب مقفل. ابحث عن المفتاح.",
		"got_key": "التقطت مفتاح المخرج.",
		"door_open": "الباب الثقيل يُفتح بصوت مزعج...",
	},
}

var master_volume: float = 85.0
var ambient_volume: float = 70.0
var sfx_volume: float = 80.0
var quality: String = "Medium"
var cinematic_fog: bool = true
var camera_sensitivity: float = 50.0
var invert_y: bool = false
var language: String = "en"


func text(key: String) -> String:
	var dict: Dictionary = STRINGS.get(language, STRINGS["en"])
	return String(dict.get(key, STRINGS["en"].get(key, key)))


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	master_volume = cfg.get_value("audio", "master", master_volume)
	ambient_volume = cfg.get_value("audio", "ambient", ambient_volume)
	sfx_volume = cfg.get_value("audio", "sfx", sfx_volume)
	quality = cfg.get_value("video", "quality", quality)
	cinematic_fog = cfg.get_value("video", "cinematic_fog", cinematic_fog)
	camera_sensitivity = cfg.get_value("controls", "sensitivity", camera_sensitivity)
	invert_y = cfg.get_value("controls", "invert_y", invert_y)
	language = cfg.get_value("general", "language", language)


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "ambient", ambient_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("video", "quality", quality)
	cfg.set_value("video", "cinematic_fog", cinematic_fog)
	cfg.set_value("controls", "sensitivity", camera_sensitivity)
	cfg.set_value("controls", "invert_y", invert_y)
	cfg.set_value("general", "language", language)
	cfg.save(SAVE_PATH)


func apply_audio() -> void:
	_set_bus("Master", master_volume)
	_set_bus("Ambient", ambient_volume)
	_set_bus("Music", 100.0)
	_set_bus("SFX", sfx_volume)


func set_language(lang: String) -> void:
	if language == lang:
		return
	language = lang
	save_settings()
	language_changed.emit()


func is_low_quality() -> bool:
	return quality == "Low"


func is_high_quality() -> bool:
	return quality == "High"


func _set_bus(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(value / 100.0, 0.0001, 1.0)))
		AudioServer.set_bus_mute(idx, value <= 0.0)
