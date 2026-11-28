extends Control
## Per-map atmospheric loading screen: map artwork dimmed with vignette,
## map name, glowing crimson progress bar with percentage, and the
## developer credit. Uses real threaded loading progress when a scene is
## connected; otherwise simulates to 100% and shows an honest
## "under development" notice.

const MENU_SCENE := "res://scenes/ui/main_menu.tscn"

var _map_id := "hospital"
var _map_label := ""
var _map_texture: Texture2D
var _target_scene := ""

var _progress_bar: ProgressBar
var _percent: Label
var _status: Label
var _fake_progress := 0.0
var _done := false


func setup(map_id: String, map_label_text: String, texture: Texture2D, target_scene: String) -> void:
	_map_id = map_id
	_map_label = map_label_text
	_map_texture = texture
	_target_scene = target_scene


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	if _map_texture != null:
		var art := TextureRect.new()
		art.texture = _map_texture
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		art.modulate = Color(0.55, 0.55, 0.58)
		add_child(art)
	else:
		var grad := TextureRect.new()
		grad.texture = UIKit.placeholder_map_texture(7, Color(0.06, 0.065, 0.08), Color(0.012, 0.014, 0.018))
		grad.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		grad.stretch_mode = TextureRect.STRETCH_SCALE
		grad.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(grad)

	var vignette := TextureRect.new()
	vignette.texture = UIKit.vignette_texture()
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vignette)

	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 18)
	column.offset_left = 60.0
	column.offset_right = -60.0
	add_child(column)

	var title := UIKit.make_label("المنسيّون | THE HOLLOW", 30, Color(0.9, 0.87, 0.85))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	var map_name := UIKit.make_label(_map_label, 38, UIKit.COL_CRIMSON_BRIGHT)
	map_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(map_name)

	_status = UIKit.make_label(SettingsManager.text("loading"), 17, UIKit.COL_DIM)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_status)

	_progress_bar = UIKit.make_progress_bar()
	_progress_bar.custom_minimum_size = Vector2(0, 14)
	_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_bar.value = 0.0
	column.add_child(_progress_bar)

	_percent = UIKit.make_label("0%", 18, UIKit.COL_TEXT)
	_percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_percent)

	var credit := UIKit.make_label(UIKit.CREDIT_LINE, 14, UIKit.COL_DIM)
	credit.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	credit.anchor_left = 1.0
	credit.anchor_top = 1.0
	credit.anchor_bottom = 1.0
	credit.offset_left = -320.0
	credit.offset_top = -36.0
	credit.offset_right = -18.0
	credit.offset_bottom = -14.0
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(credit)

	if _target_scene != "" and ResourceLoader.exists(_target_scene):
		ResourceLoader.load_threaded_request(_target_scene)


func _process(delta: float) -> void:
	if _done:
		return
	_fake_progress = minf(_fake_progress + delta * 42.0, 100.0)
	var shown := _fake_progress
	if _target_scene != "" and ResourceLoader.exists(_target_scene):
		var progress: Array = []
		var status := ResourceLoader.load_threaded_get_status(_target_scene, progress)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			shown = 100.0
		elif not progress.is_empty():
			shown = maxf(_fake_progress, float(progress[0]) * 100.0)
	_progress_bar.value = shown
	_percent.text = "%d%%" % int(shown)
	if shown >= 100.0:
		_done = true
		_finish()


func _finish() -> void:
	if _target_scene != "" and ResourceLoader.exists(_target_scene):
		AudioManager.stop_ambient(0.8)
		SceneLoader.goto_scene(_target_scene)
		return
	AudioManager.play_click()
	_status.text = SettingsManager.text("under_dev")
	var back := UIKit.make_button(SettingsManager.text("back"), Vector2(220, 48))
	back.pressed.connect(func() -> void:
		AudioManager.play_click()
		AudioManager.start_ambient()
		queue_free())
	var wrap := HBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_child(back)
	add_child(wrap)
	wrap.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	wrap.anchor_left = 0.5
	wrap.anchor_right = 0.5
	wrap.anchor_top = 0.82
	wrap.anchor_bottom = 0.82
	wrap.grow_horizontal = Control.GROW_DIRECTION_BOTH
