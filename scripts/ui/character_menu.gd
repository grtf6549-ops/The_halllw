extends SubMenu
## Character selection: Female / Male survivor. Selection is stored in
## GameState and highlighted.

var _rows: Array[PanelContainer] = []


func panel_size() -> Vector2:
	var vs := get_viewport_rect().size
	return Vector2(minf(680.0, vs.x * 0.9), 0.0)


func title_text() -> String:
	return "اختر شخصيتك | CHOOSE YOUR CHARACTER"


func _populate() -> void:
	for c in GameState.CHARACTERS:
		content.add_child(_make_row(c))


func _make_row(character: Dictionary) -> PanelContainer:
	var selected: bool = GameState.selected_character == character["id"]
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 68)
	row.add_theme_stylebox_override("panel", UIKit.glass(
		Color(0.12, 0.035, 0.05, 0.8) if selected else Color(0.05, 0.05, 0.065, 0.7),
		UIKit.COL_CRIMSON if selected else UIKit.COL_BORDER, 2 if selected else 1, 8))
	_rows.append(row)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	row.add_child(h)

	var icon := UIKit.make_label("❖", 24, UIKit.COL_CRIMSON_BRIGHT if selected else UIKit.COL_DIM)
	icon.custom_minimum_size = Vector2(40, 0)
	icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(icon)

	var label := UIKit.make_label(character["label"], 18, UIKit.COL_TEXT)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(label)

	var select := UIKit.make_button(SettingsManager.text("select"), Vector2(150, 44))
	select.pressed.connect(func() -> void:
		AudioManager.play_confirm()
		GameState.selected_character = character["id"]
		GameState.save_game()
		_refresh_rows())
	h.add_child(select)
	return row


func _refresh_rows() -> void:
	_rebuild_content.call_deferred()
