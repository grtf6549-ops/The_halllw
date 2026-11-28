class_name UIKit
extends RefCounted
## Obsidian-glass style factory: dark translucent fills, weathered crimson
## borders, subtle outer glow, custom sliders. Lightweight for mobile.

const COL_GLASS := Color(0.045, 0.05, 0.065, 0.82)
const COL_GLASS_SOLID := Color(0.05, 0.055, 0.07, 0.97)
const COL_BORDER := Color(0.30, 0.33, 0.38, 0.45)
const COL_CRIMSON := Color(0.58, 0.11, 0.15)
const COL_CRIMSON_BRIGHT := Color(0.78, 0.16, 0.20)
const COL_CRIMSON_SOFT := Color(0.58, 0.11, 0.15, 0.40)
const COL_TEXT := Color(0.85, 0.87, 0.90)
const COL_DIM := Color(0.50, 0.55, 0.62)

const CREDIT_LINE := "Developed by Dz Rio 🇩🇿"
const VERSION_LINE := "v1.0.4 — Early Access"


static func glass(bg: Color, border: Color, border_w: int = 1, radius: int = 8, glow: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 20.0
	sb.content_margin_right = 20.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	if glow:
		sb.shadow_color = Color(0.58, 0.11, 0.15, 0.30)
		sb.shadow_size = 10
	return sb


static func panel_style() -> StyleBoxFlat:
	return glass(COL_GLASS, COL_CRIMSON_SOFT, 1, 10, true)


static func frame_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.58, 0.11, 0.15, 0.10)
	sb.border_color = COL_CRIMSON_BRIGHT
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0.78, 0.16, 0.20, 0.45)
	sb.shadow_size = 12
	return sb


static func make_label(txt: String, size: int, color: Color = COL_TEXT) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func make_button(txt: String, min_size: Vector2 = Vector2(340, 56)) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 21)
	b.add_theme_color_override("font_color", COL_TEXT)
	b.add_theme_color_override("font_hover_color", Color(0.96, 0.93, 0.90))
	b.add_theme_color_override("font_pressed_color", Color(0.95, 0.82, 0.84))
	b.add_theme_color_override("font_focus_color", Color(0.96, 0.93, 0.90))
	b.add_theme_color_override("font_disabled_color", COL_DIM)
	b.add_theme_stylebox_override("normal", glass(Color(0.03, 0.033, 0.045, 0.55), COL_BORDER))
	b.add_theme_stylebox_override("hover", glass(Color(0.07, 0.045, 0.05, 0.7), COL_CRIMSON_SOFT))
	b.add_theme_stylebox_override("pressed", glass(Color(0.12, 0.035, 0.05, 0.85), COL_CRIMSON, 2))
	b.add_theme_stylebox_override("focus", glass(Color(0.06, 0.04, 0.05, 0.7), COL_CRIMSON_SOFT))
	b.add_theme_stylebox_override("disabled", glass(Color(0.03, 0.033, 0.04, 0.4), Color(0.18, 0.20, 0.24, 0.3)))
	return b


static func style_slider(s: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.09, 0.095, 0.11, 0.9)
	track.border_color = COL_BORDER
	track.set_border_width_all(1)
	track.set_corner_radius_all(4)
	track.content_margin_top = 6.0
	track.content_margin_bottom = 6.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = COL_CRIMSON
	fill.set_corner_radius_all(4)
	fill.content_margin_top = 6.0
	fill.content_margin_bottom = 6.0
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", glass(Color(0.78, 0.16, 0.20), COL_CRIMSON_BRIGHT, 1, 4))


static func make_slider(value: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 100.0
	s.step = 1.0
	s.value = value
	s.custom_minimum_size = Vector2(0, 36)
	style_slider(s)
	return s


static func make_option(options: PackedStringArray, current: String) -> OptionButton:
	var o := OptionButton.new()
	for item in options:
		o.add_item(item)
	o.selected = maxi(0, options.find(current))
	o.add_theme_font_size_override("font_size", 18)
	o.add_theme_color_override("font_color", COL_TEXT)
	o.add_theme_stylebox_override("normal", glass(Color(0.05, 0.055, 0.07, 0.85), COL_BORDER, 1, 6))
	o.add_theme_stylebox_override("hover", glass(Color(0.07, 0.05, 0.06, 0.9), COL_CRIMSON_SOFT))
	o.add_theme_stylebox_override("pressed", glass(Color(0.12, 0.035, 0.05, 0.9), COL_CRIMSON))
	return o


static func make_progress_bar() -> ProgressBar:
	var p := ProgressBar.new()
	p.min_value = 0.0
	p.max_value = 100.0
	p.show_percentage = false
	p.custom_minimum_size = Vector2(0, 14)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.075, 0.09, 0.9)
	bg.border_color = COL_BORDER
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(7)
	var fg := StyleBoxFlat.new()
	fg.bg_color = COL_CRIMSON_BRIGHT
	fg.set_corner_radius_all(7)
	fg.shadow_color = Color(0.78, 0.16, 0.20, 0.6)
	fg.shadow_size = 6
	p.add_theme_stylebox_override("background", bg)
	p.add_theme_stylebox_override("fill", fg)
	return p


static func vignette_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.0))
	g.set_color(1, Color(0, 0, 0, 0.78))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 1.05)
	t.width = 512
	t.height = 512
	return t


static func placeholder_map_texture(top: Color, bottom: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, top)
	g.set_color(1, bottom)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0.5, 0.0)
	t.fill_to = Vector2(0.5, 1.0)
	t.width = 256
	t.height = 256
	return t


static func fade_in(ctrl: CanvasItem, delay: float, duration: float) -> Tween:
	var t := ctrl.create_tween()
	ctrl.modulate.a = 0.0
	t.tween_property(ctrl, "modulate:a", 1.0, duration).set_delay(delay)
	return t
