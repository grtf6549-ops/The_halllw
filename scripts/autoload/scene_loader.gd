extends Node
## Fade-to-black scene transitions. Overlay lives on layer 100 so it
## covers all menu UI.

const FADE_TIME := 0.6

var _overlay: ColorRect
var _busy := false


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_overlay = ColorRect.new()
	_overlay.color = Color(0.01, 0.012, 0.016, 1.0)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.modulate.a = 0.0
	layer.add_child(_overlay)


func goto_scene(path: String) -> void:
	if _busy:
		return
	if not ResourceLoader.exists(path):
		push_warning("SceneLoader: missing scene %s" % path)
		return
	_busy = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_overlay, "modulate:a", 1.0, FADE_TIME)
	await t.finished
	get_tree().change_scene_to_file(path)
	var t2 := create_tween()
	t2.tween_property(_overlay, "modulate:a", 0.0, FADE_TIME)
	await t2.finished
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
