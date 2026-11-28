extends Node
## Central settings store. Persists to user://settings.cfg and exposes
## simple EN/AR strings for menu text.

signal settings_changed

const SAVE_PATH := "user://settings.cfg"

const STRINGS := {
	"en": {
		"continue": "CONTINUE",
		"new_game": "NEW GAME",
		"chapters": "CHAPTERS",
		"settings": "SETTINGS",
		"extras": "EXTRAS",
		"exit": "EXIT",
		"subtitle": "SOME PLACES DON'T LET YOU LEAVE.",
		"no_save": "NO SAVED GAME FOUND",
		"master_volume": "MASTER VOLUME",
		"music_volume": "MUSIC VOLUME",
		"sfx_volume": "SFX VOLUME",
		"quality": "GRAPHICS QUALITY",
		"sensitivity": "CAMERA SENSITIVITY",
		"language": "LANGUAGE",
		"apply": "APPLY",
		"back": "BACK",
		"new_game_confirm": "Start a new game?\nAny existing save will be overwritten.",
		"yes": "YES",
		"no": "NO",
		"exit_confirm": "Leave THE HOLLOW?",
		"locked": "LOCKED",
		"available": "AVAILABLE",
		"chapter": "CHAPTER",
		"documents": "DOCUMENTS",
		"game_info": "GAME INFORMATION",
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
		"continue": "متابعة",
		"new_game": "لعبة جديدة",
		"chapters": "الفصول",
		"settings": "الإعدادات",
		"extras": "إضافات",
		"exit": "خروج",
		"subtitle": "أماكن لا تدعك ترحل.",
		"no_save": "لا توجد لعبة محفوظة",
		"master_volume": "الصوت الرئيسي",
		"music_volume": "مستوى الموسيقى",
		"sfx_volume": "المؤثرات الصوتية",
		"quality": "جودة الرسوميات",
		"sensitivity": "حساسية الكاميرا",
		"language": "اللغة",
		"apply": "تطبيق",
		"back": "رجوع",
		"new_game_confirm": "بدء لعبة جديدة؟\nسيتم الكتابة فوق أي حفظ موجود.",
		"yes": "نعم",
		"no": "لا",
		"exit_confirm": "ترغب في مغادرة THE HOLLOW؟",
		"locked": "مقفل",
		"available": "متاح",
		"chapter": "الفصل",
		"documents": "الوثائق",
		"game_info": "معلومات اللعبة",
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

var master_volume: float = 80.0
var music_volume: float = 65.0
var sfx_volume: float = 80.0
var quality: String = "Medium"
var camera_sensitivity: float = 50.0
var language: String = "en"


func text(key: String) -> String:
	var dict: Dictionary = STRINGS.get(language, STRINGS["en"])
	return String(dict.get(key, STRINGS["en"].get(key, key)))


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	master_volume = cfg.get_value("audio", "master", master_volume)
	music_volume = cfg.get_value("audio", "music", music_volume)
	sfx_volume = cfg.get_value("audio", "sfx", sfx_volume)
	quality = cfg.get_value("video", "quality", quality)
	camera_sensitivity = cfg.get_value("controls", "sensitivity", camera_sensitivity)
	language = cfg.get_value("general", "language", language)


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("video", "quality", quality)
	cfg.set_value("controls", "sensitivity", camera_sensitivity)
	cfg.set_value("general", "language", language)
	cfg.save(SAVE_PATH)
	settings_changed.emit()


func apply_audio() -> void:
	_set_bus("Master", master_volume)
	_set_bus("Music", music_volume)
	_set_bus("SFX", sfx_volume)


func _set_bus(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(value / 100.0, 0.0001, 1.0)))
		AudioServer.set_bus_mute(idx, value <= 0.0)


func is_low_quality() -> bool:
	return quality == "Low"


func is_high_quality() -> bool:
	return quality == "High"
