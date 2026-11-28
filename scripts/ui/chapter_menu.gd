extends SubMenu
## Chapter selection. Chapter 1 is available; later chapters appear locked.
## No invented content — locked chapters are not playable.

var _scroll: ScrollContainer


func title_text() -> String:
	return SettingsManager.text("chapters")


func _populate() -> void:
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(0, 320)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	_scroll.add_child(list)

	for ch in range(1, GameState.CHAPTER_TOTAL + 1):
		list.add_child(_make_chapter_row(ch))


func _make_chapter_row(chapter: int) -> Control:
	var unlocked := chapter <= GameState.unlocked_chapter
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 64)
	var style := UIKit.flat(Color(0.05, 0.058, 0.07, 0.8), UIKit.COL_BORDER if unlocked else Color(0.18, 0.20, 0.24, 0.5))
	row.add_theme_stylebox_override("panel", style)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	row.add_child(h)

	var num := UIKit.make_label("%02d" % chapter, 28, UIKit.COL_CRIMSON if unlocked else UIKit.COL_DIM)
	num.custom_minimum_size = Vector2(64, 0)
	h.add_child(num)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 2)
	info.add_child(UIKit.make_label(GameState.chapter_title(chapter), 18,
		UIKit.COL_TEXT if unlocked else UIKit.COL_DIM))
	var status := SettingsManager.text("available") if unlocked else SettingsManager.text("locked")
	info.add_child(UIKit.make_label(status, 13, UIKit.COL_CRIMSON_SOFT if unlocked else Color(0.3, 0.33, 0.38)))
	h.add_child(info)

	if unlocked:
		var play := UIKit.make_button("▶", Vector2(64, 44))
		play.pressed.connect(func() -> void:
			AudioManager.play_confirm()
			AudioManager.stop_menu_audio()
			SceneLoader.goto_scene(GameState.chapter_scene_path(chapter)))
		var wrap := VBoxContainer.new()
		wrap.alignment = BoxContainer.ALIGNMENT_CENTER
		wrap.add_child(play)
		h.add_child(wrap)
	else:
		var lock := UIKit.make_label("🔒", 20, UIKit.COL_DIM)
		lock.custom_minimum_size = Vector2(64, 0)
		lock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(lock)
	return row
