extends Control
## THE HOLLOW main menu: cinematic 3D backdrop, animated logo and buttons,
## sub-menus (settings / chapters / extras), dialogs, save-aware Continue.

const MENU_ENVIRONMENT := "res://scenes/menu/menu_environment.tscn"
const SETTINGS_MENU := "res://scenes/ui/settings_menu.tscn"
const CHAPTER_MENU := "res://scenes/ui/chapter_menu.tscn"
const EXTRAS_MENU := "res://scenes/ui/extras_menu.tscn"
const EXIT_DIALOG := "res://scenes/ui/exit_dialog.tscn"

var _ui_layer: CanvasLayer
var _fade_rect: ColorRect
var _title_block: VBoxContainer
var _buttons: VBoxContainer
var _toast: Label
var _active_panel: Control


func _ready() -> void:
	var env_scene: PackedScene = load(MENU_ENVIRONMENT)
	add_child(env_scene.instantiate())

	_ui_layer = CanvasLayer.new()
	add_child(_ui_layer)
	_build_ui()
	AudioManager.start_menu_audio()
	_run_entrance()


func _build_ui() -> void:
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.008, 0.01, 0.014, 1.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_fade_rect)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", _safe_left() + 64)
	margin.add_theme_constant_override("margin_top", _safe_top() + 40)
	margin.add_theme_constant_override("margin_right", _safe_right() + 48)
	margin.add_theme_constant_override("margin_bottom", _safe_bottom() + 32)
	_ui_layer.add_child(margin)

	_title_block = VBoxContainer.new()
	_title_block.add_theme_constant_override("separation", 4)
	_title_block.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	margin.add_child(_title_block)

	var logo := UIKit.make_label("T H E   H O L L O W", 58, Color(0.90, 0.92, 0.95))
	logo.add_theme_color_override("font_shadow_color", Color(0.4, 0.06, 0.09, 0.55))
	logo.add_theme_constant_override("shadow_offset_x", 3)
	logo.add_theme_constant_override("shadow_offset_y", 3)
	_title_block.add_child(logo)

	var sub := UIKit.make_label(SettingsManager.text("subtitle"), 17, UIKit.COL_DIM)
	_title_block.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 44)
	_title_block.add_child(spacer)

	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 12)
	_buttons.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_title_block.add_child(_buttons)

	_add_menu_button("continue", _on_continue)
	_add_menu_button("new_game", _on_new_game)
	_add_menu_button("chapters", _open_panel.bind(CHAPTER_MENU))
	_add_menu_button("settings", _open_panel.bind(SETTINGS_MENU))
	_add_menu_button("extras", _open_panel.bind(EXTRAS_MENU))
	_add_menu_button("exit", _on_exit)

	var continue_btn := _buttons.get_child(0) as Button
	if not GameState.has_save():
		continue_btn.disabled = true
		continue_btn.tooltip_text = SettingsManager.text("no_save")

	_toast = UIKit.make_label("", 17, Color(0.9, 0.75, 0.6))
	_toast.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast.anchor_top = 0.86
	_toast.anchor_bottom = 0.86
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	_ui_layer.add_child(_toast)

	var version := UIKit.make_label("v0.1.0 — STAGE 01", 13, Color(0.35, 0.40, 0.47))
	version.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version.anchor_left = 1.0
	version.anchor_top = 1.0
	version.anchor_bottom = 1.0
	version.offset_left = -220.0
	version.offset_top = -34.0
	version.offset_right = -16.0
	version.offset_bottom = -12.0
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ui_layer.add_child(version)


func _add_menu_button(text_key: String, action: Callable) -> void:
	var b := HollowMenuButton.new()
	b.text = SettingsManager.text(text_key)
	b.custom_minimum_size = Vector2(360, 56)
	b.pressed.connect(func() -> void:
		AudioManager.play_confirm()
		action.call())
	_buttons.add_child(b)


func _run_entrance() -> void:
	var t := create_tween()
	t.tween_property(_fade_rect, "modulate:a", 0.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	UIKit.fade_in(_title_block, 0.5, 1.1)
	for i in _buttons.get_child_count():
		UIKit.fade_in(_buttons.get_child(i), 1.1 + i * 0.14, 0.5)


func _safe_left() -> float:
	return _safe_area().position.x


func _safe_top() -> float:
	return _safe_area().position.y


func _safe_right() -> float:
	var sa := _safe_area()
	return maxf(0.0, get_viewport_rect().size.x - sa.end.x)


func _safe_bottom() -> float:
	var sa := _safe_area()
	return maxf(0.0, get_viewport_rect().size.y - sa.end.y)


func _safe_area() -> Rect2:
	if DisplayServer.has_feature(DisplayServer.FEATURE_SAFE_AREA):
		return DisplayServer.get_display_safe_area()
	return Rect2()


func _show_toast(msg: String) -> void:
	_toast.text = msg
	var t := create_tween()
	t.tween_property(_toast, "modulate:a", 1.0, 0.25)
	t.tween_interval(2.2)
	t.tween_property(_toast, "modulate:a", 0.0, 0.5)


func _open_panel(scene_path: String) -> void:
	if is_instance_valid(_active_panel):
		return
	var ps: PackedScene = load(scene_path)
	var panel: Control = ps.instantiate()
	_ui_layer.add_child(panel)
	_active_panel = panel
	panel.tree_exited.connect(func() -> void: _active_panel = null)


func _on_continue() -> void:
	if not GameState.has_save():
		_show_toast(SettingsManager.text("no_save"))
		return
	if GameState.load_last_save():
		_start_chapter(GameState.current_chapter)


func _on_new_game() -> void:
	_show_confirm(SettingsManager.text("new_game_confirm"), func() -> void:
		GameState.start_new_game()
		_start_chapter(1))


func _on_exit() -> void:
	_open_panel(EXIT_DIALOG)


func _start_chapter(chapter: int) -> void:
	AudioManager.stop_menu_audio()
	var path := GameState.chapter_scene_path(chapter)
	if path.is_empty() or not ResourceLoader.exists(path):
		_show_toast("CHAPTER %d — UNDER DEVELOPMENT" % chapter)
		AudioManager.start_menu_audio()
		return
	AudioManager.play_confirm()
	SceneLoader.goto_scene(path)


func _show_confirm(message: String, on_yes: Callable) -> void:
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text = message
	dialog.title = "THE HOLLOW"
	dialog.ok_button_text = SettingsManager.text("yes")
	dialog.cancel_button_text = SettingsManager.text("no")
	dialog.confirmed.connect(on_yes)
	add_child(dialog)
	dialog.popup_centered(Vector2i(460, 180))
