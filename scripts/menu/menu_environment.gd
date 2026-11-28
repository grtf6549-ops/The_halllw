extends Node3D
## Cinematic main-menu environment: abandoned psychiatric hospital behind a
## broken iron gate, surrounded by forest. Built entirely from Godot
## primitives and materials — no external assets, Android-friendly.

const MOON_DIR := Vector3(-0.35, -0.65, -0.25)

var _camera: Camera3D
var _moon: DirectionalLight3D
var _flicker_windows: Array[StandardMaterial3D] = []
var _silhouette: Node3D
var _rng := RandomNumberGenerator.new()
var _time := 0.0


func _ready() -> void:
	_rng.seed = 20250101
	_build_world()
	SettingsManager.settings_changed.connect(_apply_quality)
	_apply_quality()


func _build_world() -> void:
	_camera = Camera3D.new()
	_camera.position = Vector3(0.0, 2.2, 10.5)
	_camera.fov = 62.0
	add_child(_camera)
	_camera.current = true

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.02, 0.035, 0.06)
	sky_mat.sky_horizon_color = Color(0.05, 0.07, 0.10)
	sky_mat.ground_bottom_color = Color(0.01, 0.012, 0.016)
	sky_mat.ground_horizon_color = Color(0.04, 0.055, 0.08)
	sky_mat.sun_angle_max = 8.0
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.045, 0.06, 0.085)
	env.fog_density = 0.012
	env.fog_sky_affect = 0.6
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.05
	world_env.environment = env
	add_child(world_env)

	_moon = DirectionalLight3D.new()
	_moon.light_color = Color(0.62, 0.72, 0.88)
	_moon.light_energy = 0.55
	_moon.rotation = Vector3(-0.95, -0.4, 0.0)
	_moon.shadow_enabled = true
	add_child(_moon)

	var fill := DirectionalLight3D.new()
	fill.light_color = Color(0.30, 0.36, 0.46)
	fill.light_energy = 0.12
	fill.rotation = Vector3(-0.5, 2.4, 0.0)
	add_child(fill)

	_build_ground()
	_build_gate()
	_build_hospital()
	_build_forest()
	_build_particles()
	_build_silhouette()


func _build_ground() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(220.0, 220.0)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.045, 0.05, 0.058)
	mat.metallic = 0.55
	mat.roughness = 0.28
	ground.mesh.material = mat
	add_child(ground)

	for i in 10:
		var puddle := MeshInstance3D.new()
		var quad := PlaneMesh.new()
		var s := _rng.randf_range(1.5, 4.5)
		quad.size = Vector2(s, s * _rng.randf_range(0.5, 0.9))
		puddle.mesh = quad
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color(0.02, 0.025, 0.035, 0.85)
		pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pmat.metallic = 0.9
		pmat.roughness = 0.05
		puddle.mesh.material = pmat
		puddle.position = Vector3(_rng.randf_range(-14.0, 14.0), 0.012, _rng.randf_range(-4.0, 9.0))
		add_child(puddle)


func _build_gate() -> void:
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.055, 0.06, 0.07)
	iron.metallic = 0.75
	iron.roughness = 0.45

	for px in [-4.4, 4.4]:
		var pillar := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.1, 4.2, 1.1)
		pillar.mesh = box
		pillar.mesh.material = iron
		pillar.position = Vector3(px, 2.1, 4.0)
		add_child(pillar)

	var crossbar := MeshInstance3D.new()
	var bar := BoxMesh.new()
	bar.size = Vector3(9.9, 0.22, 0.22)
	crossbar.mesh = bar
	crossbar.mesh.material = iron
	crossbar.position = Vector3(0.0, 4.1, 4.0)
	add_child(crossbar)

	for i in 14:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.09, 3.9, 0.09)
		b.mesh = bm
		b.mesh.material = iron
		var x := -3.9 + i * 0.6
		b.position = Vector3(x, 1.95, 4.0)
		if i == 4 or i == 5:
			b.rotation.z = 0.28
			b.position.y = 1.7
		elif i == 11:
			b.rotation.z = -0.2
		add_child(b)

	var ajar := Node3D.new()
	ajar.position = Vector3(2.0, 0.0, 4.0)
	ajar.rotation.y = -0.55
	add_child(ajar)
	for i in 6:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.09, 3.8, 0.09)
		b.mesh = bm
		b.mesh.material = iron
		b.position = Vector3(-1.5 + i * 0.6, 1.9, 0.0)
		ajar.add_child(b)
	var frame := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(3.6, 0.18, 0.14)
	frame.mesh = fm
	frame.mesh.material = iron
	frame.position = Vector3(0.0, 3.85, 0.0)
	ajar.add_child(frame)


func _build_hospital() -> void:
	var facade_mat := StandardMaterial3D.new()
	facade_mat.albedo_color = Color(0.085, 0.09, 0.10)
	facade_mat.roughness = 0.9

	var facade := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(46.0, 18.0, 8.0)
	facade.mesh = box
	facade.mesh.material = facade_mat
	facade.position = Vector3(0.0, 9.0, -46.0)
	add_child(facade)

	var portico := MeshInstance3D.new()
	var pbox := BoxMesh.new()
	pbox.size = Vector3(10.0, 1.0, 6.0)
	portico.mesh = pbox
	portico.mesh.material = facade_mat
	portico.position = Vector3(0.0, 6.5, -40.0)
	add_child(portico)

	for px in [-4.0, 4.0]:
		var col := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(1.0, 6.0, 1.0)
		col.mesh = cm
		col.mesh.material = facade_mat
		col.position = Vector3(px, 3.0, -38.5)
		add_child(col)

	for row in 3:
		for col_i in 9:
			var lit := _rng.randf() < 0.22
			var win := MeshInstance3D.new()
			var quad := PlaneMesh.new()
			quad.size = Vector2(1.3, 2.0)
			win.mesh = quad
			var wmat := StandardMaterial3D.new()
			if lit:
				wmat.albedo_color = Color(0.55, 0.48, 0.30)
				wmat.emission_enabled = true
				wmat.emission = Color(0.85, 0.68, 0.38)
				wmat.emission_energy_multiplier = 1.6
				if _rng.randf() < 0.5:
					_flicker_windows.append(wmat)
			else:
				wmat.albedo_color = Color(0.012, 0.014, 0.018)
			win.mesh.material = wmat
			win.position = Vector3(-18.0 + col_i * 4.5, 4.5 + row * 5.0, -41.95)
			add_child(win)


func _build_forest() -> void:
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.05, 0.045, 0.04)
	bark.roughness = 1.0
	var canopy := StandardMaterial3D.new()
	canopy.albedo_color = Color(0.018, 0.028, 0.022)
	canopy.roughness = 1.0

	for i in 46:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * _rng.randf_range(7.0, 42.0)
		var z := _rng.randf_range(-30.0, 6.0)
		if absf(x) < 6.5 and z > 0.0:
			continue
		var h := _rng.randf_range(6.0, 12.0)
		var tree := Node3D.new()
		tree.position = Vector3(x, 0.0, z)
		tree.rotation.y = _rng.randf_range(0.0, TAU)

		var trunk := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.16
		cyl.bottom_radius = 0.3
		cyl.height = h
		trunk.mesh = cyl
		trunk.mesh.material = bark
		trunk.position.y = h * 0.5
		tree.add_child(trunk)

		for layer in 3:
			var cone := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.02
			cm.bottom_radius = 1.9 - layer * 0.5
			cm.height = 2.6
			cone.mesh = cm
			cone.mesh.material = canopy
			cone.position.y = h * 0.55 + layer * 1.6
			tree.add_child(cone)
		add_child(tree)


func _build_particles() -> void:
	var mist := CPUParticles3D.new()
	mist.amount = 24
	mist.lifetime = 7.0
	mist.preprocess = 6.0
	mist.mesh = QuadMesh.new()
	mist.mesh.size = Vector2(3.5, 3.5)
	var mmat := StandardMaterial3D.new()
	mmat.albedo_color = Color(0.4, 0.47, 0.58, 0.05)
	mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mist.mesh.material = mmat
	mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	mist.emission_box_extents = Vector3(26.0, 2.5, 18.0)
	mist.direction = Vector3(0.6, 0.02, 0.1)
	mist.spread = 12.0
	mist.gravity = Vector3.ZERO
	mist.initial_velocity_min = 0.25
	mist.initial_velocity_max = 0.7
	mist.position = Vector3(0.0, 1.6, -6.0)
	add_child(mist)

	var dust := CPUParticles3D.new()
	dust.amount = 20
	dust.lifetime = 5.0
	dust.preprocess = 4.0
	dust.mesh = QuadMesh.new()
	dust.mesh.size = Vector2(0.06, 0.06)
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.7, 0.75, 0.85, 0.35)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dust.mesh.material = dmat
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(10.0, 3.0, 8.0)
	dust.gravity = Vector3(0.0, -0.05, 0.0)
	dust.initial_velocity_min = 0.05
	dust.initial_velocity_max = 0.2
	dust.position = Vector3(0.0, 2.0, 2.0)
	add_child(dust)


func _build_silhouette() -> void:
	_silhouette = Node3D.new()
	_silhouette.position = Vector3(1.5, 0.0, -20.0)
	add_child(_silhouette)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.005, 0.006, 0.008)
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.22
	cap.height = 1.5
	body.mesh = cap
	body.mesh.material = mat
	body.position.y = 0.95
	_silhouette.add_child(body)
	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.13
	sph.height = 0.26
	head.mesh = sph
	head.mesh.material = mat
	head.position.y = 1.82
	_silhouette.add_child(head)


func _process(delta: float) -> void:
	_time += delta
	var drift := sin(_time * 0.11)
	var drift2 := cos(_time * 0.07)
	_camera.position.x = drift * 0.55
	_camera.position.y = 2.2 + drift2 * 0.18
	_camera.rotation.y = deg_to_rad(-4.0) + drift * 0.012
	_camera.rotation.x = deg_to_rad(-3.0) + drift2 * 0.008
	_moon.light_energy = 0.55 + sin(_time * 0.23) * 0.05
	for i in _flicker_windows.size():
		var w := _flicker_windows[i]
		var n := sin(_time * (0.9 + i * 0.37) + float(i) * 2.1)
		w.emission_energy_multiplier = 1.6 + (0.7 if n > 0.86 else 0.0)
	if is_instance_valid(_silhouette):
		_silhouette.rotation.y = sin(_time * 0.05) * 0.15


func _apply_quality() -> void:
	var low := SettingsManager.is_low_quality()
	_moon.shadow_enabled = not low
	get_viewport().scaling_3d_scale = 0.7 if low else 1.0
	for child in get_children():
		if child is CPUParticles3D:
			child.amount = 10 if low else 24
