class_name SubMenu
extends Control
## Base for full-screen menu panels: dim backdrop + centered dark panel
## with a title and a Back control. Subclasses fill the body via _populate().

signal closed

var panel: PanelContainer
var body: VBoxContainer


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
	panel.custom_minimum_size = Vector2(minf(760.0, get_viewport_rect().size.x * 0.82), 0)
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

	body.add_child(UIKit.make_label(title_text(), 30, Color(0.90, 0.92, 0.95)))
	var rule := ColorRect.new()
	rule.color = UIKit.COL_CRIMSON_SOFT
	rule.custom_minimum_size = Vector2(0, 2)
	body.add_child(rule)

	_populate()

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.custom_minimum_size = Vector2(0, 8)
	body.add_child(spacer)

	var back := UIKit.make_button(SettingsManager.text("back"), Vector2(220, 48))
	back.pressed.connect(func() -> void:
		AudioManager.play_click()
		_close())
	var back_wrap := HBoxContainer.new()
	back_wrap.alignment = BoxContainer.ALIGNMENT_END
	back_wrap.add_child(back)
	body.add_child(back_wrap)

	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.3)


func title_text() -> String:
	return "MENU"


func _populate() -> void:
	pass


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
	closed.emit()
	queue_free()
