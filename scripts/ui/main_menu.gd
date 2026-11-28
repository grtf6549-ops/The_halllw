extends Control
## "المنسيّون | THE HOLLOW" main menu.
## Full-screen dynamic background cycling across the 4 map images every
## 3 seconds with alpha cross-fades and a gentle scale/pan tween, framed by
## a soft vignette and gothic corner ornaments. The glowing crimson
## selection frame + ornamental pointer lock to the active/tapped button.
##
## Assign the 4 map textures in the Inspector: MainMenu > Script >
## Background Textures (Forest, House, Hospital, Sewers order). When empty,
## dark gradient placeholders are generated so the menu always works.

const CYCLE_SECONDS := 3.0
const FADE_SECONDS := 1.1

const MAP_MENU := "res://scenes/ui/map_menu.tscn"
const CHARACTER_MENU := "res://scenes/ui/character_menu.tscn"
const SETTINGS_MENU := "res://scenes/ui/settings_menu.tscn"
const CREDITS_MENU := "res://scenes/ui/credits_menu.tscn"
const EXIT_DIALOG := "res://scenes/ui/exit_dialog.tscn"
const LOADING_SCREEN := "res://scenes/ui/loading_screen.tscn"

@export var background_textures: Array[Texture2D] = []

var _layer_a: TextureRect
var _layer_b: TextureRect
var _front_is_a := true
var _cycle_index := 0
var _cycle_accum := 0.0
var _textures: Array[Texture2D] = []

var _frame: Panel
var _frame_sb: StyleBoxFlat
var _pointer: Label
var _buttons: Array[Button] = []
var _active_panel: Control
var _pulse_time := 0.0


func _ready() -> void:
	_textures = background_textures.duplicate()
	if _textures.is_empty():
		_textures = _make_placeholder_textures()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	_build_background()
	_build_ui()
	AudioManager.start_ambient()

	var frame_move := func(btn: Button) -> void: _move_frame(btn)
	for b in _buttons:
		b.focus_entered.connect(frame_move.bind(b))
		b.mouse_entered.connect(frame_move.bind(b))
		b.pressed.connect(frame_move.bind(b))

	_run_entrance()
	_move_frame.call_deferred(_buttons[0], true)


func _process(delta: float) -> void:
	_pulse_time += delta
	if is_instance_valid(_frame_sb):
		_frame_sb.shadow_color.a = 0.32 + 0.10 * sin(_pulse_time * 2.2)
	_cycle_accum += delta
	if _cycle_accum >= CYCLE_SECONDS:
		_cycle_accum = 0.0
		_crossfade_to_next()


func _make_placeholder_textures() -> Array[Texture2D]:
	var arr: Array[Texture2D] = [
		UIKit.placeholder_map_texture(Color(0.045, 0.075, 0.05), Color(0.01, 0.016, 0.012)),
		UIKit.placeholder_map_texture(Color(0.07, 0.055, 0.04), Color(0.015, 0.012, 0.01)),
		UIKit.placeholder_map_texture(Color(0.05, 0.06, 0.075), Color(0.012, 0.014, 0.02)),
		UIKit.placeholder_map_texture(Color(0.035, 0.05, 0.04), Color(0.008, 0.012, 0.01)),
	]
	return arr


func _build_background() -> void:
	_layer_a = _make_bg_layer(_textures[0])
	_layer_b = _make_bg_layer(_textures[1 % _textures.size()])
	_layer_b.modulate.a = 0.0

	var vignette := TextureRect.new()
	vignette.texture = UIKit.vignette_texture()
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vignette)

	add_child(GothicCorners.new())


func _make_bg_layer(tex: Texture2D) -> TextureRect:
	var layer := TextureRect.new()
	layer.texture = tex
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.pivot_offset = get_viewport_rect().size * 0.5
	add_child(layer)
	return layer


func _crossfade_to_next() -> void:
	_cycle_index = (_cycle_index + 1) % _textures.size()
	var front := _layer_a if _front_is_a else _layer_b
	var back := _layer_b if _front_is_a else _layer_a
	_front_is_a = not _front_is_a

	back.texture = _textures[_cycle_index]
	back.modulate.a = 0.0
	back.pivot_offset = back.size * 0.5
	back.scale = Vector2(1.05, 1.05)

	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(back, "modulate:a", 1.0, FADE_SECONDS)
	t.tween_property(back, "scale", Vector2.ONE, CYCLE_SECONDS) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(front, "scale", Vector2(1.04, 1.04), CYCLE_SECONDS) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(func() -> void: front.modulate.a = 0.0)


func _build_ui() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 6)
	center.add_child(column)

	var title := UIKit.make_label("المنسيّون | THE HOLLOW", 46, Color(0.90, 0.87, 0.85))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_shadow_color", Color(0.3, 0.04, 0.06, 0.7))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	column.add_child(title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 30)
	column.add_child(spacer)

	var buttons_box := VBoxContainer.new()
	buttons_box.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons_box.add_theme_constant_override("separation", 10)
	column.add_child(buttons_box)

	_frame = Panel.new()
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_sb = UIKit.frame_style()
	_frame.add_theme_stylebox_override("panel", _frame_sb)
	_frame.z_index = 1
	add_child(_frame)

	_pointer = Label.new()
	_pointer.text = "❖"
	_pointer.add_theme_font_size_override("font_size", 18)
	_pointer.add_theme_color_override("font_color", UIKit.COL_CRIMSON_BRIGHT)
	_pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_pointer)

	_add_button(buttons_box, "إبدأ اللعبة | PLAY", _open_map_selection)
	_add_button(buttons_box, "الشخصيات | CHARACTERS", _open_panel.bind(CHARACTER_MENU))
	_add_button(buttons_box, "الاعدادات | SETTINGS", _open_panel.bind(SETTINGS_MENU))
	_add_button(buttons_box, "الاعتمادات | CREDITS", _open_panel.bind(CREDITS_MENU))
	_add_button(buttons_box, "خروج | QUIT", _open_panel.bind(EXIT_DIALOG))

	var version := UIKit.make_label(UIKit.VERSION_LINE, 14, UIKit.COL_DIM)
	version.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	version.anchor_top = 1.0
	version.anchor_bottom = 1.0
	version.offset_left = 18.0
	version.offset_top = -34.0
	version.offset_right = 260.0
	version.offset_bottom = -12.0
	add_child(version)

	var credit := UIKit.make_label(UIKit.CREDIT_LINE, 14, UIKit.COL_DIM)
	credit.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	credit.anchor_left = 1.0
	credit.anchor_top = 1.0
	credit.anchor_bottom = 1.0
	credit.offset_left = -320.0
	credit.offset_top = -34.0
	credit.offset_right = -18.0
	credit.offset_bottom = -12.0
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(credit)


func _add_button(parent: Container, label: String, action: Callable) -> void:
	var b := UIKit.make_button(label, Vector2(380, 58))
	b.pressed.connect(func() -> void:
		AudioManager.play_confirm()
		action.call())
	parent.add_child(b)
	_buttons.append(b)


func _move_frame(btn: Button, instant: bool = false) -> void:
	var target_pos := btn.global_position - Vector2(12.0, 8.0)
	var target_size := btn.size + Vector2(24.0, 16.0)
	_pointer.position = Vector2(-16.0, target_size.y * 0.5 - 13.0)
	if instant:
		_frame.position = target_pos
		_frame.size = target_size
		return
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(_frame, "position", target_pos, 0.18) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(_frame, "size", target_size, 0.18) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _run_entrance() -> void:
	UIKit.fade_in(_layer_a, 0.0, 0.9)
	for i in _buttons.size():
		UIKit.fade_in(_buttons[i], 0.35 + i * 0.12, 0.45)


func _open_panel(scene_path: String) -> void:
	if is_instance_valid(_active_panel):
		return
	var ps: PackedScene = load(scene_path)
	var panel: Control = ps.instantiate()
	add_child(panel)
	_active_panel = panel
	panel.tree_exited.connect(func() -> void: _active_panel = null)


func _open_map_selection() -> void:
	if is_instance_valid(_active_panel):
		return
	var ps: PackedScene = load(MAP_MENU)
	var panel: Control = ps.instantiate()
	panel.map_chosen.connect(_on_map_chosen)
	add_child(panel)
	_active_panel = panel
	panel.tree_exited.connect(func() -> void: _active_panel = null)


func _on_map_chosen(map_id: String, index: int) -> void:
	GameState.current_map = map_id
	if is_instance_valid(_active_panel):
		_active_panel.close()
	var loading: Control = load(LOADING_SCREEN).instantiate()
	loading.setup(map_id, GameState.map_label(map_id),
		_textures[index % _textures.size()], GameState.map_scene_path(map_id))
	add_child(loading)
	_active_panel = loading
	loading.tree_exited.connect(func() -> void: _active_panel = null)
