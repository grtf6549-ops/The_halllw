class_name PillSwitch
extends Control
## Custom pill toggle switch (no default checkbox look). Drawn in _draw —
## no textures, no shaders, mobile-cheap.

signal toggled(is_on: bool)

var is_on := false:
	set(value):
		is_on = value
		queue_redraw()


var _knob_pos := 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(64, 32)
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_knob_pos = 1.0 if is_on else 0.0
	resized.connect(func() -> void: queue_redraw())


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_flip()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_flip()


func _flip() -> void:
	is_on = not is_on
	var t := create_tween()
	t.tween_property(self, "_knob_pos", 1.0 if is_on else 0.0, 0.16) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	AudioManager.play_click()
	toggled.emit(is_on)


func set_silent(value: bool) -> void:
	is_on = value
	_knob_pos = 1.0 if value else 0.0


func _draw() -> void:
	var w := size.x
	var h := size.y
	var track_on := Color(0.58, 0.11, 0.15, 0.85)
	var track_off := Color(0.10, 0.105, 0.125, 0.9)
	draw_rect(Rect2(Vector2.ZERO, size), track_off if not is_on else track_on)
	var border := UIKit.COL_CRIMSON_BRIGHT if is_on else UIKit.COL_BORDER
	var r := h * 0.5
	var pts := PackedVector2Array()
	var steps := 20
	for i in steps + 1:
		var a := TAU * i / steps
		pts.append(Vector2(r + cos(a) * r, r + sin(a) * r))
	_draw_rounded_track(border)
	var knob_r := h * 0.38
	var cx := lerpf(knob_r + 3.0, w - knob_r - 3.0, _knob_pos)
	draw_circle(Vector2(cx, h * 0.5), knob_r, Color(0.88, 0.89, 0.92))


func _draw_rounded_track(border: Color) -> void:
	var h := size.y
	draw_arc(Vector2(h * 0.5, h * 0.5), h * 0.5 - 1.0, PI * 0.5, PI * 1.5, 12, border, 1.5)
	draw_arc(Vector2(size.x - h * 0.5, h * 0.5), h * 0.5 - 1.0, -PI * 0.5, PI * 0.5, 12, border, 1.5)
	draw_line(Vector2(h * 0.5, 1.0), Vector2(size.x - h * 0.5, 1.0), border, 1.5)
	draw_line(Vector2(h * 0.5, h - 1.0), Vector2(size.x - h * 0.5, h - 1.0), border, 1.5)
