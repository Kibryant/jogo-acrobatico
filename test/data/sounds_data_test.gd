# TASK-12.6: the sounds of the combat tokens as design data (DEC-0031 §1, §4 and §5).
# sounds_v0.tres holds one sound per sound of the token table (visual-e-audio.md, "Os três canais
# por estado"), each a mono WAV of a CC0 pack in assets/third_party (DEC-0029; F-224; F-225), with
# its level, where it starts and its pitch, the choices and the numbers of visual-e-audio.md, "O som
# na tela", Claude's v0 reading (DEC-0017): the "clang" of the parry the loudest of them, and the
# charged's long sound the only one whose pitch rises.
extends GdUnitTestSuite

const SOUNDS_V0 := "res://data/sounds_v0.tres"
const THIRD_PARTY := "res://assets/third_party/"
const HAIR := 1e-9 # floating-point slack, not a design number

# visual-e-audio.md, "O som na tela", the table: the field, its file, its level in dB and where it
# starts in ms. Every pitch is 1,0 but the charged's, which rises from 0,8 to 1,25.
const STARNINJAS := "res://assets/third_party/starninjas/sword_sound_effects/"
const IMPACT := "res://assets/third_party/kenney/impact_sounds/"
const RPG := "res://assets/third_party/kenney/rpg_audio/"
const TABLE: Array[Array] = [
	["light_windup", STARNINJAS + "sword_4.wav", -9.0, 0],
	["charged_windup", STARNINJAS + "sword_10.wav", -8.0, 180],
	["guard_break_windup", IMPACT + "impact_wood_heavy_002.wav", -3.0, 0],
	["swing", STARNINJAS + "sword_6.wav", -5.0, 0],
	["guard_raise", RPG + "cloth_2.wav", -14.0, 0],
	["parry_window", IMPACT + "impact_metal_light_002.wav", -10.0, 0],
	["feint", RPG + "metal_latch.wav", -4.0, 0],
	["hit", IMPACT + "impact_punch_medium_000.wav", -3.0, 0],
	["armor_hit", IMPACT + "impact_soft_medium_002.wav", -9.0, 0],
	["block", IMPACT + "impact_plate_heavy_003.wav", -6.0, 0],
	["parry", STARNINJAS + "sword_clash_1.wav", 0.0, 0],
	["grab", IMPACT + "impact_punch_heavy_004.wav", -3.0, 0],
	["tech", RPG + "belt_handle_1.wav", -4.0, 0],
]
const CHARGED_PITCH_START := 0.8
const CHARGED_PITCH_END := 1.25


func _sounds() -> SoundsData:
	var resource: Resource = load(SOUNDS_V0)
	assert(resource is SoundsData, "%s must load as a SoundsData" % SOUNDS_V0)
	return resource as SoundsData


func _sound(field: String) -> SoundData:
	var value: Object = _sounds().get(field)
	assert_bool(value is SoundData).override_failure_message("%s is not a SoundData" % field) \
			.is_true()
	if value is SoundData:
		return value as SoundData
	return null


func test_the_sounds_load_as_sounds_data() -> void:
	assert_object(load(SOUNDS_V0)).is_instanceof(SoundsData)


# One sound per sound of the table, each from its file: thirteen fields, thirteen files.
func test_every_sound_of_the_table_has_its_own_file() -> void:
	var files: Dictionary[String, String] = { }
	for row: Array in TABLE:
		var field: String = row[0]
		var sound := _sound(field)
		if sound == null:
			continue
		assert_object(sound.stream).override_failure_message("%s has no stream" % field) \
				.is_not_null()
		if sound.stream == null:
			continue
		assert_str(sound.stream.resource_path).override_failure_message(field).is_equal(row[1])
		files[sound.stream.resource_path] = field
	assert_int(files.size()).is_equal(TABLE.size())


# DEC-0031 §4: "Efeitos curtos em WAV mono com Trim"; DEC-0029 §3: the packs in assets/third_party.
func test_every_sound_is_a_mono_wav_of_a_pack() -> void:
	for row: Array in TABLE:
		var field: String = row[0]
		var sound := _sound(field)
		if sound == null or sound.stream == null:
			continue
		assert_str(sound.stream.resource_path).override_failure_message(field) \
				.starts_with(THIRD_PARTY)
		assert_bool(sound.stream is AudioStreamWAV).override_failure_message(field).is_true()
		if sound.stream is AudioStreamWAV:
			var wav := sound.stream as AudioStreamWAV
			assert_bool(wav.stereo).override_failure_message("%s is stereo" % field).is_false()


func test_every_level_and_start_is_the_v0_reading() -> void:
	for row: Array in TABLE:
		var field: String = row[0]
		var sound := _sound(field)
		if sound == null:
			continue
		var level: float = row[2]
		var start: int = row[3]
		assert_float(sound.volume_db).override_failure_message(field).is_equal_approx(level, HAIR)
		assert_int(sound.start_ms).override_failure_message(field).is_equal(start)


# visual-e-audio.md, "Os três canais por estado": "o 'clang' no acerto, o mais forte".
func test_the_clang_of_the_parry_is_the_loudest_sound() -> void:
	var clang := _sound("parry")
	for row: Array in TABLE:
		var field: String = row[0]
		var sound := _sound(field)
		if field == "parry" or sound == null or clang == null:
			continue
		assert_float(sound.volume_db).override_failure_message(field).is_less(clang.volume_db)
	assert_float(clang.volume_db).is_less_equal(0.0)


# DEC-0031 §1: the charged's windup, "Som longo, subindo"; every other sound keeps its pitch.
func test_only_the_charged_sound_rises() -> void:
	for row: Array in TABLE:
		var field: String = row[0]
		var sound := _sound(field)
		if sound == null:
			continue
		if field == "charged_windup":
			assert_float(sound.pitch_start).is_equal_approx(CHARGED_PITCH_START, HAIR)
			assert_float(sound.pitch_end).is_equal_approx(CHARGED_PITCH_END, HAIR)
			assert_float(sound.pitch_end).is_greater(sound.pitch_start)
		else:
			assert_float(sound.pitch_start).override_failure_message(field).is_equal_approx(
				1.0,
				HAIR,
			)
			assert_float(sound.pitch_end).override_failure_message(field).is_equal_approx(1.0, HAIR)
