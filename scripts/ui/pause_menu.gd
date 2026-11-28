extends SubMenu
## In-game pause: obsidian-glass panel with Resume (back) and Main Menu.

signal resume_requested


func title_text() -> String:
	return "إيقاف مؤقت | PAUSED"


func back_label() -> String:
	return SettingsManager.text("resume")


func _populate() -> void:
	var menu := UIKit.make_button(SettingsManager.text("main_menu"), Vector2(320, 48))
	menu.pressed.connect(func() -> void:
		AudioManager.play_click()
		AudioManager.stop_ambient(0.6)
		SceneLoader.goto_scene("res://scenes/ui/main_menu.tscn"))
	var wrap := HBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_child(menu)
	content.add_child(wrap)


func _refresh_texts() -> void:
	pass
