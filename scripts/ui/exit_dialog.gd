extends SubMenu
## Quit confirmation matching the mockup: YES, QUIT / NO, CANCEL.


func title_text() -> String:
	return "خروج | QUIT"


func _populate() -> void:
	var msg := UIKit.make_label(SettingsManager.text("quit_confirm"), 18, UIKit.COL_TEXT)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(0, 70)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(msg)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)

	var yes := UIKit.make_button(SettingsManager.text("yes_quit"), Vector2(220, 50))
	yes.add_theme_stylebox_override("hover", UIKit.glass(Color(0.14, 0.03, 0.05, 0.9), UIKit.COL_CRIMSON, 2))
	yes.pressed.connect(func() -> void:
		AudioManager.play_confirm()
		get_tree().quit())
	row.add_child(yes)

	var no := UIKit.make_button(SettingsManager.text("no_cancel"), Vector2(220, 50))
	no.pressed.connect(func() -> void:
		AudioManager.play_click()
		_close())
	row.add_child(no)
	content.add_child(row)
