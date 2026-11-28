extends SubMenu
## Map selection: Forest / House / Hospital / Sewers.
## Only Hospital has a connected environment today; the others enter the
## loading screen and end in an honest "under development" notice.

signal map_chosen(map_id: String, map_index: int)

var _status_labels: Array[Label] = []


func panel_size() -> Vector2:
	var vs := get_viewport_rect().size
	return Vector2(minf(720.0, vs.x * 0.9), 0.0)


func title_text() -> String:
	return "اختر الخريطة | SELECT MAP"


func _populate() -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	content.add_child(grid)

	for i in GameState.MAPS.size():
		var map: Dictionary = GameState.MAPS[i]
		var playable := GameState.map_scene_path(map["id"]) != ""
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(300, 84)
		var border := UIKit.COL_CRIMSON_SOFT if playable else UIKit.COL_BORDER
		cell.add_theme_stylebox_override("panel", UIKit.glass(Color(0.05, 0.05, 0.065, 0.7), border, 1, 8))

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		cell.add_child(vb)

		var name_l := UIKit.make_label(map["label"], 19, UIKit.COL_TEXT if playable else UIKit.COL_DIM)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(name_l)

		var status := UIKit.make_label(
			"متاح | AVAILABLE" if playable else SettingsManager.text("under_dev"),
			12, UIKit.COL_CRIMSON_BRIGHT if playable else UIKit.COL_DIM)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(status)
		_status_labels.append(status)

		if playable:
			cell.gui_input.connect(_on_cell_input.bind(i))
			cell.mouse_filter = Control.MOUSE_FILTER_STOP
		grid.add_child(cell)


func _on_cell_input(event: InputEvent, index: int) -> void:
	var pressed := false
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true
	if pressed:
		AudioManager.play_confirm()
		map_chosen.emit(GameState.MAPS[index]["id"], index)
