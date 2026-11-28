extends SubMenu
## Credits screen matching the mockup: thanks message + developer credit.

var _title_label: Label


func title_text() -> String:
	return "الاعتمادات | CREDITS"


func _populate() -> void:
	_title_label = UIKit.make_label("", 17, UIKit.COL_TEXT)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_label.custom_minimum_size = Vector2(0, 150)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(_title_label)

	var credit := UIKit.make_label(UIKit.CREDIT_LINE, 20, UIKit.COL_CRIMSON_BRIGHT)
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(credit)

	var version := UIKit.make_label(UIKit.VERSION_LINE, 13, UIKit.COL_DIM)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(version)
	_apply_texts()


func _apply_texts() -> void:
	_title_label.text = "شكرًا لتحميلك اللعبة ودعمك.\n"
	_title_label.text += "نتمنى لك رحلة مرعبة ممتعة.\n\n"
	_title_label.text += "Thank you for downloading and supporting the game.\n"
	_title_label.text += "Enjoy the journey into the hollow."


func _refresh_texts() -> void:
	_apply_texts()
