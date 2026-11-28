extends Node
## Procedural audio. All streams are synthesized at startup so the
## project ships with no external audio dependencies and no missing paths.

const CLICK_HZ := 720.0
const SAMPLE_RATE := 22050

var _ambience_player: AudioStreamPlayer
var _wind_player: AudioStreamPlayer
var _click_player: AudioStreamPlayer
var _confirm_player: AudioStreamPlayer

var _ambience_started := false


func _ready() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")
	SettingsManager.apply_audio()

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.bus = "Music"
	_ambience_player.stream = _make_hospital_ambience()
	add_child(_ambience_player)

	_wind_player = AudioStreamPlayer.new()
	_wind_player.bus = "Music"
	_wind_player.volume_db = -8.0
	_wind_player.stream = _make_wind_loop()
	add_child(_wind_player)

	_click_player = AudioStreamPlayer.new()
	_click_player.bus = "SFX"
	_click_player.stream = _make_click()
	add_child(_click_player)

	_confirm_player = AudioStreamPlayer.new()
	_confirm_player.bus = "SFX"
	_confirm_player.stream = _make_confirm()
	add_child(_confirm_player)


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")


func start_menu_audio() -> void:
	_ambience_started = true
	_ambience_player.volume_db = 0.0
	_wind_player.volume_db = -8.0
	_ambience_player.play()
	_wind_player.play()


func stop_menu_audio() -> void:
	if _ambience_started:
		_ambience_started = false
		var t := create_tween()
		t.set_parallel(true)
		t.tween_property(_ambience_player, "volume_db", -40.0, 1.2)
		t.tween_property(_wind_player, "volume_db", -40.0, 1.2)
		t.chain().tween_callback(_stop_all_ambience)


func _stop_all_ambience() -> void:
	_ambience_player.stop()
	_wind_player.stop()
	_ambience_player.volume_db = 0.0
	_wind_player.volume_db = -8.0


func play_click() -> void:
	_click_player.play()


func play_confirm() -> void:
	_confirm_player.play()


func _wav_from(pcm: PackedByteArray, loop: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = pcm
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = pcm.size() / 2
	return stream


func _make_click() -> AudioStreamWAV:
	var frames := int(SAMPLE_RATE * 0.07)
	var pcm := PackedByteArray()
	pcm.resize(frames * 2)
	for i in frames:
		var t := float(i) / SAMPLE_RATE
		var env := pow(1.0 - float(i) / frames, 3.0)
		var v := sin(TAU * CLICK_HZ * t) * env * 0.35
		pcm.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	return _wav_from(pcm, false)


func _make_confirm() -> AudioStreamWAV:
	var frames := int(SAMPLE_RATE * 0.22)
	var pcm := PackedByteArray()
	pcm.resize(frames * 2)
	for i in frames:
		var t := float(i) / SAMPLE_RATE
		var env := pow(1.0 - float(i) / frames, 2.0)
		var hz := 460.0 if t < 0.1 else 690.0
		var v := sin(TAU * hz * t) * env * 0.3
		pcm.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	return _wav_from(pcm, false)


func _make_wind_loop() -> AudioStreamWAV:
	var seconds := 6.0
	var frames := int(SAMPLE_RATE * seconds)
	var pcm := PackedByteArray()
	pcm.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var prev := 0.0
	var lfo_phase := 0.0
	for i in frames:
		lfo_phase += TAU / (SAMPLE_RATE * 2.7)
		var gust := 0.55 + 0.45 * sin(lfo_phase) * sin(lfo_phase * 0.37)
		prev = lerpf(prev, rng.randf_range(-1.0, 1.0), 0.02)
		var v := prev * gust * 0.5
		pcm.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	return _wav_from(pcm, true)


func _make_hospital_ambience() -> AudioStreamWAV:
	var seconds := 8.0
	var frames := int(SAMPLE_RATE * seconds)
	var pcm := PackedByteArray()
	pcm.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var drone_a := 0.0
	var drone_b := 0.0
	var hum_phase := 0.0
	for i in frames:
		hum_phase += TAU * 46.0 / SAMPLE_RATE
		drone_a = lerpf(drone_a, rng.randf_range(-1.0, 1.0), 0.005)
		drone_b = lerpf(drone_b, rng.randf_range(-1.0, 1.0), 0.0013)
		var v := drone_b * 0.28 + drone_a * 0.08 + sin(hum_phase) * 0.05
		pcm.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	return _wav_from(pcm, true)
