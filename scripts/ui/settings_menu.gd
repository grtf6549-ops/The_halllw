extends SubMenu
## Functional settings screen. Values persist only on APPLY.

var _master: HSlider
var _music: HSlider
var _sfx: HSlider
var _quality: OptionButton
var _sensitivity: HSlider
var _language: OptionButton

var _pending := {}


func title_text() -> String:
	return SettingsManager.text("settings")


func _populate() -> void:
	_master = _volume_row(SettingsManager.text("master_volume"), SettingsManager.master_volume,
		func(v: float) -> void: SettingsManager.master_volume = v)
	_music = _volume_row(SettingsManager.text("music_volume"), SettingsManager.music_volume,
		func(v: float) -> void: SettingsManager.music_volume = v)
	_sfx = _volume_row(SettingsManager.text("sfx_volume"), SettingsManager.sfx_volume,
		func(v: float) -> void: SettingsManager.sfx_volume = v)
	_sfx.value_changed.connect(func(_v: float) -> void: AudioManager.play_click())

	_quality = UIKit.make_option(PackedStringArray(["Low", "Medium", "High"]), SettingsManager.quality)
	_quality.item_selected.connect(func(idx: int) -> void: _pending["quality"] = ["Low", "Medium", "High"][idx])
	_add_row(SettingsManager.text("quality"), _quality)

	_sensitivity = UIKit.make_slider(SettingsManager.camera_sensitivity)
	_sensitivity.value_changed.connect(func(v: float) -> void: _pending["sensitivity"] = v)
	_add_row(SettingsManager.text("sensitivity"), _sensitivity)

	var lang_labels := PackedStringArray(["English", "العربية"])
	var current_lang := "English" if SettingsManager.language == "en" else "العربية"
	_language = UIKit.make_option(lang_labels, current_lang)
	_language.item_selected.connect(func(idx: int) -> void: _pending["language"] = "en" if idx == 0 else "ar")
	_add_row(SettingsManager.text("language"), _language)

	var apply := UIKit.make_button(SettingsManager.text("apply"), Vector2(220, 48))
	apply.pressed.connect(_on_apply)
	var wrap := HBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_END
	wrap.add_child(apply)
	body.add_child(wrap)


func _volume_row(label: String, value: float, setter: Callable) -> HSlider:
	var s := UIKit.make_slider(value)
	s.value_changed.connect(func(v: float) -> void:
		setter.call(v)
		SettingsManager.apply_audio())
	_add_row(label, s)
	return s


func _add_row(label: String, control: Control) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.add_child(UIKit.make_label(label, 15, UIKit.COL_DIM))
	var holder := HBoxContainer.new()
	holder.add_child(control)
	if control is HSlider:
		var val := UIKit.make_label(str(int(control.value)), 16, UIKit.COL_TEXT)
		val.custom_minimum_size = Vector2(46, 0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		control.value_changed.connect(func(v: float) -> void: val.text = str(int(v)))
		holder.add_child(val)
	row.add_child(holder)
	body.add_child(row)


func _on_apply() -> void:
	if _pending.has("quality"):
		SettingsManager.quality = _pending["quality"]
	if _pending.has("sensitivity"):
		SettingsManager.camera_sensitivity = _pending["sensitivity"]
	if _pending.has("language"):
		SettingsManager.language = _pending["language"]
	SettingsManager.save_settings()
	SettingsManager.apply_audio()
	AudioManager.play_confirm()
