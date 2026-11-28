class_name HollowMenuButton
extends Button
## Dark cinematic menu button: thin border, crimson focus state,
## directional indicator, smooth press animation.

var _indicator: Label
var _base_scale := Vector2.ONE


func _ready() -> void:
	pivot_offset = size * 0.5
	resized.connect(func() -> void: pivot_offset = size * 0.5)

	_indicator = Label.new()
	_indicator.text = "▸"
	_indicator.add_theme_font_size_override("font_size", 18)
	_indicator.add_theme_color_override("font_color", UIKit.COL_CRIMSON)
	_indicator.position = Vector2(14, (size.y - 26) * 0.5)
	_indicator.size = Vector2(22, 26)
	_indicator.modulate.a = 0.0
	_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_indicator)

	mouse_entered.connect(_on_highlight)
	focus_entered.connect(_on_highlight)
	mouse_exited.connect(_on_unhighlight)
	focus_exited.connect(_on_unhighlight)
	button_down.connect(_on_down)
	button_up.connect(_on_up)


func _on_highlight() -> void:
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(_indicator, "modulate:a", 1.0, 0.15)
	t.tween_property(self, "scale", _base_scale * 1.02, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _on_unhighlight() -> void:
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(_indicator, "modulate:a", 0.0, 0.2)
	t.tween_property(self, "scale", _base_scale, 0.2)


func _on_down() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", _base_scale * 0.965, 0.06)


func _on_up() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", _base_scale, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
