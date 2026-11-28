extends SubMenu
## Settings: Audio (Master / Ambient / SFX), Graphics (quality + cinematic
## fog), Controls (sensitivity + invert Y), Language. All values apply live
## and persist. Content scrolls on small screens with generous bottom
## padding so nothing is clipped on mobile.

var _scroll: ScrollContainer
var _sections: VBoxContainer
var _rows := {}


func panel_size() -> Vector2:
	var vs := get_viewport_rect().size
	return Vector2(minf(720.0, vs.x * 0.9), minf(600.0, vs.y * 0.88))


func title_text() -> String:
	return "الاعدادات | SETTINGS"


func _populate() -> void:
	if _scroll == null:
		_scroll = ScrollContainer.new()
		_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		content.add_child(_scroll)
		_sections = VBoxContainer.new()
		_sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_sections.add_theme_constant_override("separation", 16)
		_scroll.add_child(_sections)
	for c in _sections.get_children():
		c.queue_free()

	_section("الصوت | AUDIO")
	_slider_row("master_volume", SettingsManager.master_volume, func(v: float) -> void:
		SettingsManager.master_volume = v
		SettingsManager.apply_audio()
		SettingsManager.save_settings())
	_slider_row("ambient_volume", SettingsManager.ambient_volume, func(v: float) -> void:
		SettingsManager.ambient_volume = v
		SettingsManager.apply_audio()
		SettingsManager.save_settings())
	_slider_row("sfx_volume", SettingsManager.sfx_volume, func(v: float) -> void:
		SettingsManager.sfx_volume = v
		SettingsManager.apply_audio()
		SettingsManager.save_settings()
		AudioManager.play_click())

	_section("الرسوميات | GRAPHICS")
	_option_row("quality", PackedStringArray(["Low", "Medium", "High"]), SettingsManager.quality,
		func(idx: int) -> void:
			SettingsManager.quality = ["Low", "Medium", "High"][idx]
			SettingsManager.save_settings())
	_switch_row("cinematic_fog", SettingsManager.cinematic_fog, func(on: bool) -> void:
		SettingsManager.cinematic_fog = on
		SettingsManager.save_settings())

	_section("التحكم | CONTROLS")
	_slider_row("sensitivity", SettingsManager.camera_sensitivity, func(v: float) -> void:
		SettingsManager.camera_sensitivity = v
		SettingsManager.save_settings())
	_switch_row("invert_y", SettingsManager.invert_y, func(on: bool) -> void:
		SettingsManager.invert_y = on
		SettingsManager.save_settings())

	_section("اللغة | LANGUAGE")
	var langs := PackedStringArray(["English", "العربية"])
	var current := "English" if SettingsManager.language == "en" else "العربية"
	var opt := UIKit.make_option(langs, current)
	opt.item_selected.connect(func(idx: int) -> void:
		SettingsManager.set_language("en" if idx == 0 else "ar"))
	_rows["language"] = _row_label(SettingsManager.text("language"), opt, "")

	var pad := Control.new()
	pad.custom_minimum_size = Vector2(0, 56)
	_sections.add_child(pad)


func _section(title: String) -> void:
	var l := UIKit.make_label(title, 15, UIKit.COL_CRIMSON_BRIGHT)
	_sections.add_child(l)
	var rule := ColorRect.new()
	rule.color = UIKit.COL_CRIMSON_SOFT
	rule.custom_minimum_size = Vector2(0, 1)
	_sections.add_child(rule)


func _row_label(label_text: String, control: Control, suffix: String) -> Dictionary:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var top := HBoxContainer.new()
	var l := UIKit.make_label(label_text, 15, UIKit.COL_DIM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(l)
	if suffix != "":
		var val := UIKit.make_label(suffix, 15, UIKit.COL_TEXT)
		val.custom_minimum_size = Vector2(46, 0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		top.add_child(val)
		row.set_meta("value_label", val)
	row.add_child(top)
	row.add_child(control)
	_sections.add_child(row)
	return {"label": l, "row": row}


func _slider_row(key: String, value: float, on_change: Callable) -> void:
	var s := UIKit.make_slider(value)
	s.value_changed.connect(func(v: float) -> void:
		on_change.call(v)
		var d: Dictionary = _rows.get(key, {})
		if d.has("row") and d["row"].has_meta("value_label"):
			(d["row"].get_meta("value_label") as Label).text = str(int(v)))
	_rows[key] = _row_label(SettingsManager.text(key), s, str(int(value)))


func _option_row(key: String, options: PackedStringArray, current: String, on_change: Callable) -> void:
	var o := UIKit.make_option(options, current)
	o.item_selected.connect(func(idx: int) -> void: on_change.call(idx))
	_rows[key] = _row_label(SettingsManager.text(key), o, "")


func _switch_row(key: String, value: bool, on_change: Callable) -> void:
	var sw := PillSwitch.new()
	sw.set_silent(value)
	sw.toggled.connect(func(on: bool) -> void: on_change.call(on))
	_rows[key] = _row_label(SettingsManager.text(key), sw, "")


func _refresh_texts() -> void:
	_rebuild_sections.call_deferred()


func _rebuild_sections() -> void:
	for c in _sections.get_children():
		c.free()
	_populate()
