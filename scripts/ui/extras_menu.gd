extends SubMenu
## Extras: readable in-world documents and game information.

const DOCUMENTS := [
	{
		"title": "ADMISSION FORM — PATIENT 0113",
		"body": """ASHGROVE PSYCHIATRIC HOSPITAL
Admission record — copy 3 of 4.

Patient transferred from county custody.
Night terrors. Claims the walls 'breathe' after lights-out.

Assigned to Ward C. Restricted visitor access.
Note from staff physician: do not schedule evaluations after 11 PM.""",
	},
	{
		"title": "MAINTENANCE LOG — FINAL ENTRY",
		"body": """October 12th.

East wing power is failing again. Replaced breakers twice this month.
The lights in the corridor flicker in a pattern. Not electrical.
I counted. Seven short, one long. Every night, 3:14 AM.

I'm not staying for the night shift again.""",
	},
]


func title_text() -> String:
	return SettingsManager.text("extras")


func _populate() -> void:
	body.add_child(UIKit.make_label(SettingsManager.text("documents"), 16, UIKit.COL_DIM))
	for doc in DOCUMENTS:
		var b := UIKit.make_button(doc["title"], Vector2(0, 50))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_open_document.bind(doc))
		body.add_child(b)

	body.add_child(Control.new())

	body.add_child(UIKit.make_label(SettingsManager.text("game_info"), 16, UIKit.COL_DIM))
	var info_text := "THE HOLLOW — Stage 01\n"
	info_text += "Genre: Psychological survival horror\n"
	info_text += "Engine: Godot 4\nTarget: Android (landscape)\nVersion 0.1.0"
	var info := UIKit.make_label(info_text, 14, UIKit.COL_DIM)
	info.custom_minimum_size = Vector2(0, 110)
	body.add_child(info)


func _open_document(doc: Dictionary) -> void:
	var reader := PanelContainer.new()
	reader.add_theme_stylebox_override("panel", UIKit.panel_style())
	reader.custom_minimum_size = Vector2(minf(620.0, get_viewport_rect().size.x * 0.8), 0)
	var vs := get_viewport_rect().size * 0.5 - Vector2(minf(620.0, get_viewport_rect().size.x * 0.8), 300.0) * 0.5
	reader.position = vs
	add_child(reader)

	var margin := MarginContainer.new()
	for m in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(m, 30)
	reader.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	margin.add_child(vb)

	vb.add_child(UIKit.make_label(doc["title"], 20, UIKit.COL_CRIMSON))
	var rule := ColorRect.new()
	rule.color = UIKit.COL_CRIMSON_SOFT
	rule.custom_minimum_size = Vector2(0, 2)
	vb.add_child(rule)
	var text := UIKit.make_label(doc["body"], 16, UIKit.COL_TEXT)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(0, 260)
	vb.add_child(text)

	var close := UIKit.make_button(SettingsManager.text("back"), Vector2(200, 46))
	close.pressed.connect(func() -> void:
		AudioManager.play_click()
		reader.queue_free())
	var wrap := HBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_END
	wrap.add_child(close)
	vb.add_child(wrap)
