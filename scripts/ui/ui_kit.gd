class_name UIKit
extends RefCounted
## Shared style factory for the restrained dark menu interface.

const COL_BG := Color(0.03, 0.035, 0.045, 0.92)
const COL_PANEL := Color(0.05, 0.058, 0.072, 0.97)
const COL_BORDER := Color(0.28, 0.33, 0.40, 0.55)
const COL_TEXT := Color(0.82, 0.86, 0.91)
const COL_DIM := Color(0.45, 0.51, 0.60)
const COL_CRIMSON := Color(0.64, 0.12, 0.17)
const COL_CRIMSON_SOFT := Color(0.64, 0.12, 0.17, 0.35)


static func flat(bg: Color, border: Color, border_w: int = 1, radius: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18.0
	sb.content_margin_right = 18.0
	sb.content_margin_top = 10.0
	sb.content_margin_bottom = 10.0
	return sb


static func panel_style() -> StyleBoxFlat:
	return flat(COL_PANEL, COL_BORDER, 1, 6)


static func make_label(txt: String, size: int, color: Color = COL_TEXT) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func make_button(txt: String, min_size: Vector2 = Vector2(320, 54)) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 21)
	b.add_theme_color_override("font_color", COL_TEXT)
	b.add_theme_color_override("font_hover_color", Color(0.95, 0.96, 0.98))
	b.add_theme_color_override("font_pressed_color", Color(0.95, 0.85, 0.86))
	b.add_theme_color_override("font_disabled_color", COL_DIM)
	b.add_theme_color_override("font_focus_color", Color(0.95, 0.96, 0.98))
	b.add_theme_stylebox_override("normal", flat(Color(0.04, 0.045, 0.055, 0.55), Color(0.25, 0.30, 0.37, 0.5)))
	b.add_theme_stylebox_override("hover", flat(Color(0.07, 0.08, 0.10, 0.7), COL_CRIMSON_SOFT))
	b.add_theme_stylebox_override("pressed", flat(Color(0.10, 0.03, 0.045, 0.85), COL_CRIMSON))
	b.add_theme_stylebox_override("focus", flat(Color(0.06, 0.07, 0.09, 0.7), COL_CRIMSON_SOFT))
	b.add_theme_stylebox_override("disabled", flat(Color(0.035, 0.04, 0.05, 0.4), Color(0.2, 0.22, 0.26, 0.3)))
	return b


static func make_slider(value: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 100.0
	s.step = 1.0
	s.value = value
	s.custom_minimum_size = Vector2(0, 32)
	s.add_theme_stylebox_override("slider", flat(Color(0.10, 0.115, 0.14), Color(0.2, 0.24, 0.3), 1, 2))
	return s


static func make_option(options: PackedStringArray, current: String) -> OptionButton:
	var o := OptionButton.new()
	for item in options:
		o.add_item(item)
	o.selected = maxi(0, options.find(current))
	o.add_theme_font_size_override("font_size", 18)
	o.add_theme_color_override("font_color", COL_TEXT)
	o.add_theme_stylebox_override("normal", flat(Color(0.06, 0.07, 0.09, 0.8), COL_BORDER, 1, 3))
	o.add_theme_stylebox_override("hover", flat(Color(0.08, 0.09, 0.12, 0.85), COL_CRIMSON_SOFT))
	o.add_theme_stylebox_override("pressed", flat(Color(0.10, 0.03, 0.045, 0.9), COL_CRIMSON))
	return o


## Staggered fade-in. Container-managed controls cannot be position-tweened
## reliably, so the entrance uses opacity only.
static func fade_in(ctrl: CanvasItem, delay: float, duration: float) -> Tween:
	var t := ctrl.create_tween()
	ctrl.modulate.a = 0.0
	t.tween_property(ctrl, "modulate:a", 1.0, duration).set_delay(delay)
	return t
