# Criterion 3 of TASK-12.6: the "leitura" bus and its sidechain (DEC-0031 §4; visual-e-audio.md,
# "O som na tela"). Godot loads res://default_bus_layout.tres when the project starts, the default
# of audio/buses/default_bus_layout, so every run has the three buses: "musica" and "ambiente", each
# with a compressor whose sidechain is "leitura", and "leitura" to their right, since Godot mixes
# the buses from the last to the first and a sidechain must be mixed before the bus it lowers.
# While a sound plays on "leitura", music and ambience go down about 12 dB, and come back after it.
# The drop is measured in the engine itself: without a screen, Godot's dummy audio driver still
# mixes in real time, in blocks of about 93 ms, and every bus keeps the peak of its last block.
# A steady tone plays on "musica" and on "ambiente", and a steady burst on "leitura" at the peak of
# the loudest token, the "clang" at 0 dB on a file at -1 dBFS, and at that of the quietest, the
# guard's rise at -14 dB: Godot's compressor lowers in proportion to how far the sidechain is above
# its threshold, and its mix keeps a quarter of the music unlowered, so the drop stays near 12 dB at
# any level a token plays at (20 log10 0,25 = -12,04 dB, arithmetic).
extends GdUnitTestSuite

const LAYOUT := "res://default_bus_layout.tres"
const READING := &"leitura"
const DUCKED: Array[StringName] = [&"musica", &"ambiente"]
# DEC-0031 §4: "em uns 12 dB". The slack covers the meter, which reads one block's peak.
const DUCK_DB := 12.0
const DUCK_SLACK_DB := 1.5
# Back after the token: within this of where it was. Not a design number.
const BACK_SLACK_DB := 1.0
# The tones under test: the music and the ambience at -20 dBFS, two notes apart.
const TONE_DB := -20.0
const TONE_HZ: Array[float] = [440.0, 220.0]
const BURST_HZ := 1000.0
# The loudest token's peak and the quietest's, in dBFS (sounds_v0.tres: each file peaks at
# -1 dBFS; the clang plays at 0 dB, the guard's rise at -14 dB).
const LOUDEST_DB := -1.0
const QUIETEST_DB := -15.0
# ms: the timing of a measurement, wide enough for blocks of 93 ms. Not design numbers.
const SETTLE_MS := 500
const BURST_MS := 700
const DUCK_FROM_MS := 250
const BACK_AFTER_MS := 900
const RATE := 44100

var _players: Array[AudioStreamPlayer] = []


func after_test() -> void:
	for player: AudioStreamPlayer in _players:
		if is_instance_valid(player):
			player.stop()
			player.free()
	_players.clear()


func test_godot_loads_this_layout_when_the_project_starts() -> void:
	assert_str(str(ProjectSettings.get_setting("audio/buses/default_bus_layout"))).is_equal(LAYOUT)
	assert_bool(ResourceLoader.exists(LAYOUT)).is_true()
	assert_object(load(LAYOUT)).is_instanceof(AudioBusLayout)


func test_the_reading_bus_comes_after_the_buses_it_lowers() -> void:
	var reading := AudioServer.get_bus_index(READING)
	assert_int(reading).override_failure_message("no bus leitura").is_greater(0)
	assert_str(String(AudioServer.get_bus_send(reading))).is_equal("Master")
	for bus_name: StringName in DUCKED:
		var bus := AudioServer.get_bus_index(bus_name)
		assert_int(bus).override_failure_message("no bus %s" % bus_name).is_greater(0)
		assert_int(bus).override_failure_message("%s after leitura" % bus_name).is_less(reading)
		assert_str(String(AudioServer.get_bus_send(bus))).is_equal("Master")


func test_music_and_ambience_each_have_a_compressor_keyed_by_the_reading_bus() -> void:
	for bus_name: StringName in DUCKED:
		var bus := AudioServer.get_bus_index(bus_name)
		assert_int(AudioServer.get_bus_effect_count(bus)).is_equal(1)
		var effect := AudioServer.get_bus_effect(bus, 0)
		assert_bool(effect is AudioEffectCompressor).override_failure_message(bus_name).is_true()
		if effect is AudioEffectCompressor:
			var compressor := effect as AudioEffectCompressor
			assert_str(String(compressor.sidechain)).is_equal(String(READING))
			assert_bool(AudioServer.is_bus_effect_enabled(bus, 0)).is_true()


func test_the_loudest_token_lowers_music_and_ambience_about_12_db_and_they_come_back() -> void:
	await _assert_ducks(LOUDEST_DB)


func test_the_quietest_token_lowers_them_about_12_db_too() -> void:
	await _assert_ducks(QUIETEST_DB)


# Plays the tones, then the burst at level dBFS on "leitura", and reads the meters: where they sit
# before, the lowest while the burst plays, and where they sit after it.
func _assert_ducks(level: float) -> void:
	for index: int in DUCKED.size():
		_play(DUCKED[index], _sine(TONE_HZ[index], true, 1000), TONE_DB)
	await _wait_ms(SETTLE_MS)
	var before := _peaks()
	for index: int in DUCKED.size():
		assert_float(before[index]).override_failure_message("%s is silent" % DUCKED[index]) \
				.is_equal_approx(TONE_DB, DUCK_SLACK_DB)
	_play(READING, _sine(BURST_HZ, false, BURST_MS), level)
	await _wait_ms(DUCK_FROM_MS)
	var lowest := _peaks()
	# The lowest block while the burst still plays: the window ends 100 ms before it does.
	var until := Time.get_ticks_msec() + BURST_MS - DUCK_FROM_MS - 100
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		var now := _peaks()
		for index: int in DUCKED.size():
			lowest[index] = minf(lowest[index], now[index])
	await _wait_ms(BACK_AFTER_MS)
	var after := _peaks()
	for index: int in DUCKED.size():
		var drop := before[index] - lowest[index]
		var message := "%s at %.1f dBFS: %.1f dB before, %.1f while, %.1f after" % [
			DUCKED[index],
			level,
			before[index],
			lowest[index],
			after[index],
		]
		print("sidechain: ", message)
		assert_float(drop).override_failure_message(message).is_equal_approx(DUCK_DB, DUCK_SLACK_DB)
		assert_float(after[index]).override_failure_message(message).is_equal_approx(
			before[index],
			BACK_SLACK_DB,
		)


func _peaks() -> Array[float]:
	var peaks: Array[float] = []
	for bus_name: StringName in DUCKED:
		var bus := AudioServer.get_bus_index(bus_name)
		peaks.append(AudioServer.get_bus_peak_volume_left_db(bus, 0))
	return peaks


func _wait_ms(ms: int) -> void:
	await get_tree().create_timer(ms / 1000.0).timeout


func _play(bus: StringName, stream: AudioStreamWAV, volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = bus
	player.volume_db = volume_db
	add_child(player)
	player.play()
	_players.append(player)
	return player


# A sine at full scale, 16 bits, mono: looped forever, or ms long.
static func _sine(hz: float, loop: bool, ms: int) -> AudioStreamWAV:
	var count := RATE * ms / 1000
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for index: int in count:
		bytes.encode_s16(index * 2, int(sin(TAU * hz * index / RATE) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = count
	return wav
