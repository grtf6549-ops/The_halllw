extends Node
## Procedural audio for "المنسيّون | THE HOLLOW".
## Calm, haunting dark-ambient loop (soft low pads) synthesized at startup —
## no external files, no radio static, no harsh noise. Wired to the
## Master / Ambient / SFX buses.

const SAMPLE_RATE := 22050

var _ambient_player: AudioStreamPlayer
var _click_player: AudioStreamPlayer
var _confirm_player: AudioStreamPlayer
var _ambient_on := false


func _ready() -> void:
	_ensure_bus("Ambient")
	_ensure_bus("Music")
	_ensure_bus("SFX")
	SettingsManager.apply_audio()

	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = "Ambient"
	_ambient_player.stream = _make_dark_pads()
	add_child(_ambient_player)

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


func start_ambient() -> void:
	if not _ambient_on:
		_ambient_on = true
		_ambient_player.volume_db = 0.0
		_ambient_player.play()
	else:
		var t := create_tween()
		t.tween_property(_ambient_player, "volume_db", 0.0, 1.0)


func stop_ambient(fade := 1.0) -> void:
	if not _ambient_on:
		return
	_ambient_on = false
	var t := create_tween()
	t.tween_property(_ambient_player, "volume_db", -40.0, fade)
	t.tween_callback(_ambient_player.stop)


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
		var v := sin(TAU * 720.0 * t) * env * 0.35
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


## Seamless 14-second loop of slow, low, soft pads: three detuned sines with
## gentle amplitude drift. Loop-safe: every frequency (including the drift
## LFOs) is an integer multiple of 1/14 Hz, so all phases complete exactly
## at the loop point — no crossfade needed.
func _make_dark_pads() -> AudioStreamWAV:
	var seconds := 14.0
	var frames := int(SAMPLE_RATE * seconds)
	var pcm := PackedByteArray()
	pcm.resize(frames * 2)

	var lfo := TAU / seconds
	for i in frames:
		var t := float(i) / SAMPLE_RATE
		var pad_a := sin(TAU * 55.0 * t) * (0.62 + 0.38 * sin(lfo * 1.0 * t + 0.4))
		var pad_b := sin(TAU * 82.0 * t) * (0.55 + 0.45 * sin(lfo * 3.0 * t + 2.1))
		var pad_c := sin(TAU * 110.0 * t) * (0.70 + 0.30 * sin(lfo * 2.0 * t + 4.0))
		var breath := sin(TAU * 7.0 * t) * 0.5 + sin(TAU * 5.0 * t) * 0.5
		var v := pad_a * 0.20 + pad_b * 0.12 + pad_c * 0.07 + breath * 0.02
		pcm.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0 * 0.9))
	return _wav_from(pcm, true)
