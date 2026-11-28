extends Node3D
## Chapter 1 — "Ashgrove Ward". A short first-person escape: find the
## exit key, open the exit door, leave. Built procedurally, Android-friendly.

const MENU_SCENE := "res://scenes/ui/main_menu.tscn"

var player: Player
var _objective: Label
var _prompt: Label
var _note_overlay: Control
var _has_key := false
var _door_open := false
var _interactables: Array[Dictionary] = []
var _ceil_lamp: OmniLight3D
var _lamp_mat: StandardMaterial3D
var _time := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 777
	_build_level()
	_spawn_player()
	_build_hud()
	AudioManager.start_menu_audio()


func _build_level() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.005, 0.006, 0.008)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.06, 0.07, 0.09)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.02, 0.025, 0.035)
	env.fog_density = 0.05
	world_env.environment = env
	add_child(world_env)

	var concrete := StandardMaterial3D.new()
	concrete.albedo_color = Color(0.13, 0.135, 0.14)
	concrete.roughness = 0.95
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.09, 0.095, 0.10)
	floor_mat.metallic = 0.2
	floor_mat.roughness = 0.5
	var door_mat := StandardMaterial3D.new()
	door_mat.albedo_color = Color(0.16, 0.11, 0.08)
	door_mat.roughness = 0.85

	_box(Vector3(4.0, 0.1, 34.0), Vector3(0.0, 0.0, -14.0), floor_mat)
	_box(Vector3(4.0, 0.1, 34.0), Vector3(0.0, 3.0, -14.0), concrete)
	_box(Vector3(0.1, 3.0, 34.0), Vector3(-2.0, 1.5, -14.0), concrete)
	_box(Vector3(0.1, 3.0, 34.0), Vector3(2.0, 1.5, -14.0), concrete)

	for i in 5:
		var gurney := Node3D.new()
		gurney.position = Vector3(-1.35, 0.0, -6.0 - i * 5.5)
		add_child(gurney)
		var top := _mesh(Vector3(0.7, 0.08, 1.9), concrete)
		top.position.y = 0.75
		gurney.add_child(top)
		for leg in 4:
			var lx := -0.28 if leg % 2 == 0 else 0.28
			var lz := -0.8 if leg < 2 else 0.8
			var leg_m := _mesh(Vector3(0.05, 0.75, 0.05), concrete)
			leg_m.position = Vector3(lx, 0.375, lz)
			gurney.add_child(leg_m)

	_box(Vector3(4.2, 6.0, 0.2), Vector3(0.0, 3.0, -31.0), concrete)

	var door := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(1.4, 2.4, 0.12)
	door.mesh = dm
	door.mesh.material = door_mat
	door.position = Vector3(0.0, 1.2, -30.7)
	door.name = "ExitDoor"
	add_child(door)
	_interactables.append({"node": door, "type": "door"})

	var exit_light := OmniLight3D.new()
	exit_light.light_color = Color(0.5, 0.75, 1.0)
	exit_light.light_energy = 1.4
	exit_light.omni_range = 7.0
	exit_light.position = Vector3(0.0, 2.6, -32.2)
	add_child(exit_light)

	var key := MeshInstance3D.new()
	var km := BoxMesh.new()
	km.size = Vector3(0.12, 0.04, 0.3)
	key.mesh = km
	var key_mat := StandardMaterial3D.new()
	key_mat.albedo_color = Color(0.75, 0.62, 0.3)
	key_mat.emission_enabled = true
	key_mat.emission = Color(0.85, 0.68, 0.28)
	key_mat.emission_energy_multiplier = 1.2
	key.mesh.material = key_mat
	key.position = Vector3(-1.35, 0.86, -17.3)
	key.name = "ExitKey"
	add_child(key)
	_interactables.append({"node": key, "type": "key"})

	var crate := _box(Vector3(0.5, 0.7, 0.5), Vector3(1.5, 0.35, -11.2), concrete)
	crate.rotation.y = 0.3

	var note := MeshInstance3D.new()
	var nm := BoxMesh.new()
	nm.size = Vector3(0.28, 0.01, 0.4)
	note.mesh = nm
	var nmat := StandardMaterial3D.new()
	nmat.albedo_color = Color(0.7, 0.66, 0.55)
	note.mesh.material = nmat
	note.position = Vector3(1.5, 0.72, -11.2)
	note.rotation.y = 0.4
	note.name = "Note"
	add_child(note)
	_interactables.append({"node": note, "type": "note"})

	_ceil_lamp = OmniLight3D.new()
	_ceil_lamp.light_color = Color(0.85, 0.88, 0.9)
	_ceil_lamp.light_energy = 1.1
	_ceil_lamp.omni_range = 9.0
	_ceil_lamp.position = Vector3(0.0, 2.8, -12.0)
	add_child(_ceil_lamp)
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(0.9, 0.92, 0.95)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(0.9, 0.92, 0.95)
	_lamp_mat.emission_energy_multiplier = 1.4
	var lamp_quad := MeshInstance3D.new()
	var lq := PlaneMesh.new()
	lq.size = Vector2(0.3, 1.6)
	lamp_quad.mesh = lq
	lamp_quad.mesh.material = _lamp_mat
	lamp_quad.position = Vector3(0.0, 2.94, -12.0)
	add_child(lamp_quad)


func _spawn_player() -> void:
	player = Player.new()
	player.position = Vector3(0.0, 0.05, 2.0)
	add_child(player)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	layer.add_to_group("level_hud")
	add_child(layer)

	_objective = UIKit.make_label(SettingsManager.text("objective_key"), 19, Color(0.88, 0.90, 0.93))
	_objective.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_objective.anchor_left = 0.5
	_objective.anchor_right = 0.5
	_objective.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_objective.offset_top = 18.0
	_objective.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_objective.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(_objective)

	_prompt = UIKit.make_label("", 18, Color(0.95, 0.9, 0.8))
	_prompt.set_anchors_preset(Control.PRESET_CENTER)
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt.grow_vertical = Control.GROW_DIRECTION_BOTH
	_prompt.offset_top = 60.0
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(_prompt)

	var dot := ColorRect.new()
	dot.color = Color(1, 1, 1, 0.5)
	dot.custom_minimum_size = Vector2(4, 4)
	dot.set_anchors_preset(Control.PRESET_CENTER)
	dot.grow_horizontal = Control.GROW_DIRECTION_BOTH
	dot.grow_vertical = Control.GROW_DIRECTION_BOTH
	dot.offset_left = -2
	dot.offset_top = -2
	dot.offset_right = 2
	dot.offset_bottom = 2
	layer.add_child(dot)

	var interact := UIKit.make_button(SettingsManager.text("interact"), Vector2(150, 54))
	interact.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact.anchor_left = 1.0
	interact.anchor_top = 1.0
	interact.offset_left = -190.0
	interact.offset_top = -90.0
	interact.offset_right = -40.0
	interact.offset_bottom = -36.0
	interact.pressed.connect(_on_interact)
	layer.add_child(interact)

	var pause := UIKit.make_button("II", Vector2(54, 54))
	pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause.anchor_left = 1.0
	pause.offset_left = -70.0
	pause.offset_top = 14.0
	pause.offset_right = -16.0
	pause.offset_bottom = 68.0
	pause.pressed.connect(_open_pause)
	layer.add_child(pause)


func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.mesh.material = mat
	mi.position = pos
	add_child(mi)
	return mi


func _mesh(size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.mesh.material = mat
	return mi


func _nearest_interactable() -> Dictionary:
	var best := {}
	var best_d := 2.2
	for item in _interactables:
		var node: Node3D = item["node"]
		if not is_instance_valid(node):
			continue
		var d: float = player.global_position.distance_to(node.global_position)
		if d < best_d:
			best_d = d
			best = item
	return best


func _on_interact() -> void:
	var target := _nearest_interactable()
	if target.is_empty():
		return
	var node: Node3D = target["node"]
	match target["type"]:
		"key":
			AudioManager.play_confirm()
			_has_key = true
			node.queue_free()
			_interactables.erase(target)
			_objective.text = SettingsManager.text("objective_door")
			_show_note_overlay(SettingsManager.text("got_key"))
		"note":
			AudioManager.play_click()
			_show_note_overlay("""ORDERLY LOG — NIGHT SHIFT

3:14 AM again. The corridor light failed for the seventh time.
Something walked past the west door. Slow. Patient.

If you are reading this, take the key from the ward desk
and use the east exit. Do not look back down the corridor.""")
			node.queue_free()
			_interactables.erase(target)
		"door":
			if _door_open:
				return
			if _has_key:
				AudioManager.play_confirm()
				_door_open = true
				var t := create_tween()
				t.tween_property(node, "rotation:y", -1.6, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				t.parallel().tween_property(node, "position", node.position + Vector3(-0.65, 0.0, -0.5), 1.2)
				_show_note_overlay(SettingsManager.text("door_open"))
				_leave_level()
			else:
				AudioManager.play_click()
				_show_note_overlay(SettingsManager.text("locked_door"), 1.6)


func _show_note_overlay(text: String, auto_hide: float = 0.0) -> void:
	if is_instance_valid(_note_overlay):
		_note_overlay.queue_free()
	_note_overlay = PanelContainer.new()
	_note_overlay.add_theme_stylebox_override("panel", UIKit.panel_style())
	_note_overlay.set_anchors_preset(Control.PRESET_CENTER)
	_note_overlay.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note_overlay.grow_vertical = Control.GROW_DIRECTION_BOTH
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	_note_overlay.add_child(vb)
	var l := UIKit.make_label(text, 17, UIKit.COL_TEXT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(l)
	var close := UIKit.make_button(SettingsManager.text("back"), Vector2(180, 44))
	close.pressed.connect(func() -> void:
		AudioManager.play_click()
		_note_overlay.queue_free())
	var wrap := HBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_child(close)
	vb.add_child(wrap)
	var layer := get_tree().get_first_node_in_group("level_hud")
	if layer == null:
		layer = get_child(get_child_count() - 1)
	layer.add_child(_note_overlay)
	if auto_hide > 0.0:
		var t := create_tween()
		t.tween_interval(auto_hide)
		t.tween_property(_note_overlay, "modulate:a", 0.0, 0.4)
		t.tween_callback(_note_overlay.queue_free)


func _leave_level() -> void:
	GameState.complete_chapter(1)
	var t := create_tween()
	t.tween_interval(2.4)
	t.tween_callback(func() -> void:
		AudioManager.stop_menu_audio()
		SceneLoader.goto_scene(MENU_SCENE))


func _open_pause() -> void:
	AudioManager.play_click()
	GameState.save_game()
	var layer := get_tree().get_first_node_in_group("level_hud")
	if layer == null:
		return
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIKit.panel_style())
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)
	vb.add_child(UIKit.make_label(SettingsManager.text("paused"), 26, UIKit.COL_TEXT))
	var resume := UIKit.make_button(SettingsManager.text("resume"), Vector2(260, 50))
	resume.pressed.connect(func() -> void:
		AudioManager.play_click()
		panel.queue_free())
	vb.add_child(resume)
	var menu := UIKit.make_button(SettingsManager.text("main_menu"), Vector2(260, 50))
	menu.pressed.connect(func() -> void:
		AudioManager.stop_menu_audio()
		SceneLoader.goto_scene(MENU_SCENE))
	vb.add_child(menu)
	layer.add_child(panel)


func _process(delta: float) -> void:
	_time += delta
	var flicker := sin(_time * 17.0) > 0.93
	_lamp_mat.emission_energy_multiplier = 0.2 if flicker else 1.4
	_ceil_lamp.light_energy = 0.2 if flicker else 1.1
	var target := _nearest_interactable()
	if target.is_empty():
		_prompt.text = ""
	else:
		_prompt.text = "▲ %s" % SettingsManager.text("interact")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_on_interact()
