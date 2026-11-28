extends Node
## Save/load and chapter flow. Stores a single "last save" slot the
## CONTINUE button reads from.

const SAVE_PATH := "user://save_game.cfg"
const CHAPTER_TOTAL := 5

var current_chapter: int = 1
var unlocked_chapter: int = 1
var gameplay_ready := true


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "chapter", current_chapter)
	cfg.set_value("save", "saved_at", Time.get_datetime_string_from_system())
	cfg.set_value("progress", "unlocked_chapter", unlocked_chapter)
	cfg.save(SAVE_PATH)


func load_last_save() -> bool:
	if not has_save():
		return false
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return false
	current_chapter = int(cfg.get_value("save", "chapter", 1))
	unlocked_chapter = int(cfg.get_value("progress", "unlocked_chapter", 1))
	return true


func start_new_game() -> void:
	current_chapter = 1
	unlocked_chapter = maxi(unlocked_chapter, 1)
	save_game()


func complete_chapter(chapter: int) -> void:
	unlocked_chapter = maxi(unlocked_chapter, mini(chapter + 1, CHAPTER_TOTAL))
	current_chapter = mini(chapter + 1, CHAPTER_TOTAL)
	save_game()


func chapter_scene_path(chapter: int) -> String:
	if chapter == 1:
		return "res://scenes/game/level_01.tscn"
	return ""


func chapter_title(chapter: int) -> String:
	return "%s %d — ASHGROVE WARD" % [SettingsManager.text("chapter"), chapter]
