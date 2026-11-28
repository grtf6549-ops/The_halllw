extends Node
## Save/progress + registries for maps and characters.

const SAVE_PATH := "user://save_game.cfg"

const MAPS := [
	{"id": "forest", "label": "الغابة | FOREST"},
	{"id": "house", "label": "المنزل | HOUSE"},
	{"id": "hospital", "label": "المستشفى | HOSPITAL"},
	{"id": "sewers", "label": "المجاري | SEWERS"},
]

const CHARACTERS := [
	{"id": "female", "label": "الناجية | FEMALE SURVIVOR"},
	{"id": "male", "label": "الناجي | MALE SURVIVOR"},
]

var current_map: String = "hospital"
var selected_character: String = "female"


func map_label(map_id: String) -> String:
	for m in MAPS:
		if m["id"] == map_id:
			return m["label"]
	return map_id.to_upper()


func character_label(character_id: String) -> String:
	for c in CHARACTERS:
		if c["id"] == character_id:
			return c["label"]
	return character_id.to_upper()


## Returns the playable scene for a map, or "" when the environment is not
## connected yet (next step). Only Hospital exists today.
func map_scene_path(map_id: String) -> String:
	if map_id == "hospital":
		return "res://scenes/game/level_01.tscn"
	return ""


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "map", current_map)
	cfg.set_value("save", "character", selected_character)
	cfg.set_value("save", "saved_at", Time.get_datetime_string_from_system())
	cfg.save(SAVE_PATH)


func load_last_save() -> bool:
	if not has_save():
		return false
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return false
	current_map = String(cfg.get_value("save", "map", "hospital"))
	selected_character = String(cfg.get_value("save", "character", "female"))
	return true
