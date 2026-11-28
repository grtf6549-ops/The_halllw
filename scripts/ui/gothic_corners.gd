class_name GothicCorners
extends Control
## Subtle gothic corner ornaments drawn with vector primitives — no
## textures, no shaders, negligible cost on mobile.

const C := Color(0.58, 0.11, 0.15, 0.55)
const LEN := 64.0
const MARGIN := 18.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var w := size.x
	var h := size.y
	_draw_corner(Vector2(MARGIN, MARGIN), Vector2(1, 1))
	_draw_corner(Vector2(w - MARGIN, MARGIN), Vector2(-1, 1))
	_draw_corner(Vector2(MARGIN, h - MARGIN), Vector2(1, -1))
	_draw_corner(Vector2(w - MARGIN, h - MARGIN), Vector2(-1, -1))


func _draw_corner(origin: Vector2, dir: Vector2) -> void:
	draw_line(origin, origin + Vector2(LEN * dir.x, 0), C, 2.0)
	draw_line(origin, origin + Vector2(0, LEN * dir.y), C, 2.0)
	draw_line(origin + Vector2(6 * dir.x, 6 * dir.y),
		origin + Vector2(LEN * 0.5 * dir.x, 6 * dir.y), C.darkened(0.2), 1.0)
	draw_line(origin + Vector2(6 * dir.x, 6 * dir.y),
		origin + Vector2(6 * dir.x, LEN * 0.5 * dir.y), C.darkened(0.2), 1.0)
	draw_arc(origin + Vector2(14 * dir.x, 14 * dir.y), 8.0, 0, TAU, 20, C, 1.5)
