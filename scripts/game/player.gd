class_name Player
extends CharacterBody3D
## First-person player. Touch: left 40% of screen is a virtual movement
## stick, right side is look-drag. Desktop: WASD + captured mouse.

const SPEED := 3.1
const ACCEL := 9.0
const GRAVITY := 14.0

var camera: Camera3D
var _pitch := 0.0
var _move_touch := -1
var _move_origin := Vector2.ZERO
var _stick_vector := Vector2.ZERO
var _look_touch := -1
var _look_last := Vector2.ZERO
var _joy_base: Control
var _joy_knob: Control


func _ready() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.75
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)

	camera = Camera3D.new()
	camera.position.y = 1.55
	camera.fov = 70.0
	add_child(camera)
	camera.current = true

	var lamp := SpotLight3D.new()
	lamp.light_color = Color(0.92, 0.88, 0.78)
	lamp.light_energy = 2.6
	lamp.spot_range = 14.0
	lamp.spot_angle = 32.0
	lamp.shadow_enabled = not SettingsManager.is_low_quality()
	lamp.position = Vector3(0.1, 0.0, -0.1)
	lamp.rotation.x = -0.06
	camera.add_child(lamp)

	_build_touch_ui()
	if not OS.has_feature("android"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _build_touch_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_joy_base = Control.new()
	_joy_base.visible = false
	_joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_joy_base)
	var base_circle := _make_circle(56.0, Color(1, 1, 1, 0.10))
	_joy_base.add_child(base_circle)
	_joy_knob = _make_circle(24.0, Color(1, 1, 1, 0.28))
	_joy_base.add_child(_joy_knob)
	_joy_knob.position = Vector2(16, 16)


func _make_circle(radius: float, color: Color) -> Control:
	var d := Panel.new()
	d.size = Vector2(radius * 2.0, radius * 2.0)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(int(radius))
	d.add_theme_stylebox_override("panel", sb)
	return d


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative)


func _handle_touch(event: InputEventScreenTouch) -> void:
	var half := get_viewport().get_visible_rect().size.x * 0.4
	if event.pressed:
		if event.position.x < half and _move_touch == -1:
			_move_touch = event.index
			_move_origin = event.position
			_joy_base.visible = true
			_joy_base.position = event.position - Vector2(56, 56)
		elif _look_touch == -1:
			_look_touch = event.index
			_look_last = event.position
	else:
		if event.index == _move_touch:
			_move_touch = -1
			_stick_vector = Vector2.ZERO
			_joy_base.visible = false
		elif event.index == _look_touch:
			_look_touch = -1


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == _move_touch:
		var offset := event.position - _move_origin
		if offset.length() > 56.0:
			offset = offset.normalized() * 56.0
			_move_origin = event.position - offset
			_joy_base.position = _move_origin - Vector2(56, 56)
		_stick_vector = offset / 56.0
		_joy_knob.position = Vector2(16, 16) + offset
	elif event.index == _look_touch:
		_apply_look(event.position - _look_last)
		_look_last = event.position


func _apply_look(delta_px: Vector2) -> void:
	var sens := 0.0022 * (SettingsManager.camera_sensitivity / 50.0)
	rotate_y(-delta_px.x * sens)
	_pitch = clampf(_pitch - delta_px.y * sens, -1.2, 1.2)
	camera.rotation.x = _pitch


func _physics_process(delta: float) -> void:
	var input := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward"))
	if _stick_vector.length() > 0.15:
		input = _stick_vector
	input = input.limit_length(1.0)

	var forward := -transform.basis.z
	var right := transform.basis.x
	var wish := (right * input.x - forward * input.y) * SPEED

	var vy := velocity.y
	velocity.x = move_toward(velocity.x, wish.x, ACCEL * delta * SPEED)
	velocity.z = move_toward(velocity.z, wish.z, ACCEL * delta * SPEED)
	if not is_on_floor():
		vy -= GRAVITY * delta
	velocity.y = vy
	move_and_slide()
