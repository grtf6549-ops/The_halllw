extends SubMenu
## Exit confirmation. Quitting closes the app on Android / desktop.


func title_text() -> String:
	return SettingsManager.text("exit")


func _populate() -> void:
	var msg := UIKit.make_label(SettingsManager.text("exit_confirm"), 19, UIKit.COL_TEXT)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(0, 40)
	body.add_child(msg)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)

	var yes := UIKit.make_button(SettingsManager.text("yes"), Vector2(200, 50))
	yes.add_theme_stylebox_override("hover", UIKit.flat(Color(0.14, 0.03, 0.05, 0.9), UIKit.COL_CRIMSON))
	yes.pressed.connect(func() -> void:
		AudioManager.play_confirm()
		get_tree().quit())
	row.add_child(yes)

	var no := UIKit.make_button(SettingsManager.text("no"), Vector2(200, 50))
	no.pressed.connect(func() -> void:
		AudioManager.play_click()
		_close())
	row.add_child(no)
	body.add_child(row)
