# Criterion 3 of TASK-12.6: the "leitura" bus and its sidechain (DEC-0031 §4; visual-e-audio.md,
# "O som na tela"). Godot loads res://default_bus_layout.tres when the project starts, the default
# of audio/buses/default_bus_layout, so every run has the three buses: "musica" and "ambiente", each
# with a compressor whose sidechain is "leitura", and "leitura" to their right, since Godot mixes
# the buses from the last to the first and a sidechain must be mixed before the bus it lowers.
# While a sound plays on "leitura", music and ambience go down about 12 dB, and come back after it.
# The drop is measured in the engine itself: without a screen, Godot's dummy audio driver still
# mixes in real time, in blocks of about 93 ms, and every bus keeps the peak of its last block.
# Each step waits for what the meters show, never for a fixed time: a runner that stalls the mix
# only makes the test slower, and a step gives up after PHASE_TIMEOUT_MS, which only a behaviour
# that never comes reaches.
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
# The tones settled at their level, the compressors at rest, as a test starts: the one before may
# have left them still coming back. A hair, not a design number.
const SETTLED_DB := 0.2
# The tones under test: the music and the ambience at -20 dBFS, two notes apart.
const TONE_DB := -20.0
const TONE_HZ: Array[float] = [440.0, 220.0]
const BURST_HZ := 1000.0
# The loudest token's peak and the quietest's, in dBFS (sounds_v0.tres: each file peaks at
# -1 dBFS; the clang plays at 0 dB, the guard's rise at -14 dB).
const LOUDEST_DB := -1.0
const QUIETEST_DB := -15.0
# ms of mixed audio in the burst: the mix plays all of it, however late it runs, so the drop shows
# on several blocks. Not a design number.
const BURST_MS := 700
# ms a step may wait for the meters: the tones showing, the drop, the way back. Far past the
# blocks of 93 ms and any stall of the mix a runner has. Not a design number.
const PHASE_TIMEOUT_MS := 10000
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
# once the tones show, the lowest block of each bus while the burst plays, and where they sit once
# they came back after it.
func _assert_ducks(level: float) -> void:
	for index: int in DUCKED.size():
		_play(DUCKED[index], _sine(TONE_HZ[index], true, 1000), TONE_DB)
	# Until the tones show on the meters, settled at their level.
	var before := _peaks()
	var deadline := Time.get_ticks_msec() + PHASE_TIMEOUT_MS
	while not _all_within(before, _same(TONE_DB), SETTLED_DB):
		if Time.get_ticks_msec() > deadline:
			break
		await get_tree().process_frame
		before = _peaks()
	for index: int in DUCKED.size():
		assert_float(before[index]).override_failure_message("%s is silent" % DUCKED[index]) \
				.is_equal_approx(TONE_DB, DUCK_SLACK_DB)
	var burst := _play(READING, _sine(BURST_HZ, false, BURST_MS), level)
	# Until the drop shows on both buses and the burst is over: the lowest block of each.
	var lowest: Array[float] = []
	lowest.assign(before)
	deadline = Time.get_ticks_msec() + PHASE_TIMEOUT_MS
	while burst.playing or not _all_dropped(before, lowest, DUCK_DB - DUCK_SLACK_DB):
		if Time.get_ticks_msec() > deadline:
			break
		await get_tree().process_frame
		var now := _peaks()
		for index: int in DUCKED.size():
			lowest[index] = minf(lowest[index], now[index])
	# Until they come back to where they were.
	var after := _peaks()
	deadline = Time.get_ticks_msec() + PHASE_TIMEOUT_MS
	while not _all_within(after, before, BACK_SLACK_DB):
		if Time.get_ticks_msec() > deadline:
			break
		await get_tree().process_frame
		after = _peaks()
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


# Whether every bus sits within slack dB of its own level in levels.
static func _all_within(peaks: Array[float], levels: Array[float], slack: float) -> bool:
	for index: int in peaks.size():
		if absf(peaks[index] - levels[index]) > slack:
			return false
	return true


# Whether every bus fell at least depth dB from before to lowest.
static func _all_dropped(before: Array[float], lowest: Array[float], depth: float) -> bool:
	for index: int in before.size():
		if before[index] - lowest[index] < depth:
			return false
	return true


# The same level for every bus.
static func _same(level: float) -> Array[float]:
	var levels: Array[float] = []
	for _bus: StringName in DUCKED:
		levels.append(level)
	return levels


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
