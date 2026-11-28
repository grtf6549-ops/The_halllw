class_name SubMenu
extends Control
## Obsidian-glass popup panel: dim backdrop, translucent panel with weathered
## crimson border and soft glow, lightweight open/close tweens.

signal closed

var panel: PanelContainer
var body: VBoxContainer
var content: VBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	dim.gui_input.connect(_on_dim_input)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	panel = PanelContainer.new()
	panel.custom_minimum_size = panel_size()
	panel.add_theme_stylebox_override("panel", UIKit.panel_style())
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 26)
	panel.add_child(margin)

	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	margin.add_child(body)

	body.add_child(UIKit.make_label(title_text(), 28, Color(0.92, 0.88, 0.86)))
	var rule := ColorRect.new()
	rule.color = UIKit.COL_CRIMSON_SOFT
	rule.custom_minimum_size = Vector2(0, 2)
	body.add_child(rule)

	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	body.add_child(content)

	_populate()
	content.add_child(_close_button_row())
	SettingsManager.language_changed.connect(_on_language_changed)

	modulate.a = 0.0
	panel.pivot_offset = panel.custom_minimum_size * 0.5
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "modulate:a", 1.0, 0.28)
	t.tween_property(panel, "scale", Vector2.ONE, 0.32).from(Vector2(0.96, 0.96)) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func panel_size() -> Vector2:
	var vs := get_viewport_rect().size
	return Vector2(minf(760.0, vs.x * 0.86), 0.0)


func title_text() -> String:
	return "MENU"


func _populate() -> void:
	pass


func _on_language_changed() -> void:
	_refresh_texts()


## Subclasses override: default rebuilds the content area (keeps title/back).
func _refresh_texts() -> void:
	_rebuild_content.call_deferred()


func _rebuild_content() -> void:
	for c in content.get_children():
		c.free()
	_populate()
	content.add_child(_close_button_row())


func _close_button_row(extra_before_back: Array[Button] = []) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 14)
	for b in extra_before_back:
		row.add_child(b)
	var back := UIKit.make_button(back_label(), Vector2(200, 48))
	back.pressed.connect(func() -> void:
		AudioManager.play_click()
		_close())
	row.add_child(back)
	return row


func back_label() -> String:
	return SettingsManager.text("back")


func close() -> void:
	_close()


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and not event.pressed:
		_close()
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_close()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		accept_event()
		_close()


func _close() -> void:
	SettingsManager.language_changed.disconnect(_on_language_changed)
	closed.emit()
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.2)
	t.tween_callback(queue_free)
