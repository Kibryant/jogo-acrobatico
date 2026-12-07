# TASK-12.5: the strike that descends as design data, converted once at load (DEC-0004, rule 3;
# DEC-0061; combate.md, "A matriz no tick": "Os nomes no código" and "O golpe que desce"). The data
# gains one number, CombatData.air_light_tilt_deg, 45 in combat_v0.tres (combate.md, "A lâmina e o
# contato", the row "O leve no ar: o mesmo arco, inclinado 45° para baixo"); the configuration
# gains the move `air_light` (FighterCommand.AIR_LIGHT), made from the light attack plus the tilt
# in rad (AttackConfig.tilt), with the light's times, cost, damage, stun and hitstop ("Tempos,
# custo, dano, tranco e paradinha são os do leve"); every other move has no tilt. The new names
# are read by reflection (test/core/fighter/matrix_rig.gd), so the suite loads before they exist.
extends GdUnitTestSuite

const MatrixRig := preload("res://test/core/fighter/matrix_rig.gd")

const COMBAT_V0 := "res://data/combat_v0.tres"
const HAIR := 1e-9 # floating-point slack, not a design number

const LIGHT := &"light_attack" # glossario.md, "Golpe leve"
const AIR_LIGHT := &"air_light" # glossario.md, "Golpe que desce"
# combate.md, "A lâmina e o contato": "O leve no ar: o mesmo arco, inclinado 45° para baixo".
const TILT_DEG := 45.0
# By hand: 45° are pi / 4 rad, 0,785398.
const TILT_RAD := 0.7853981633974483
# combate.md, "Os golpes e as defesas", the row "Golpe leve": 250 / 100 / 200 ms, 15 / 6 / 12
# ticks at 60; at 30 the 250 ms are the tie of 7,5 that rounds up to 8, with 3 and 6 (DEC-0022).
# 8 of stamina and 12 of damage.
const WINDUP_TICKS: Dictionary[int, int] = { 30: 8, 60: 15 }
const ACTIVE_TICKS: Dictionary[int, int] = { 30: 3, 60: 6 }
const RECOVERY_TICKS: Dictionary[int, int] = { 30: 6, 60: 12 }
const LIGHT_COST := 8.0
const LIGHT_DAMAGE := 12
# The TASK-12.5 plan: the tilt is valid from 0, the flat arc, up to but not 90°, a blade pointing
# straight down that sweeps nothing.
const IMPOSSIBLE_TILTS_DEG: Array[float] = [-1.0, 90.0, 135.0]
const POSSIBLE_TILTS_DEG: Array[float] = [0.0, 30.0, 89.0]


func _load_v0() -> CombatData:
	var resource: Resource = load(COMBAT_V0)
	assert(resource is CombatData, "%s must load as a CombatData" % COMBAT_V0)
	return resource as CombatData


func _v0_copy() -> CombatData:
	return MatrixRig.load_combat_data()


# The script variables of an object, by name.
func _fields(object: Object) -> Array[String]:
	var fields: Array[String] = []
	for property: Dictionary in object.get_property_list():
		var usage: int = property["usage"]
		var field: String = property["name"]
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not field.begins_with("_"):
			fields.append(field)
	return fields


func _assert_some_message_names(errors: PackedStringArray, field: String) -> void:
	var named := false
	for message: String in errors:
		if message.contains(field):
			named = true
	assert_bool(named).override_failure_message("no message names %s in %s" % [field, errors]) \
			.is_true()


# The strike that descends of a configuration, or null with the case failed.
func _air_light(combat: CombatConfig) -> AttackConfig:
	var attack := MatrixRig.air_light_of(combat)
	assert_object(attack).override_failure_message("CombatConfig.attacks has no %s" % AIR_LIGHT) \
			.is_not_null()
	return attack


func test_the_command_of_the_strike_that_descends_is_air_light() -> void:
	assert_str(String(MatrixRig.air_light_command())).is_equal(String(AIR_LIGHT))


func test_combat_v0_tilts_the_light_in_the_air_45_degrees() -> void:
	var degrees := MatrixRig.tilt_deg_of(_load_v0())
	assert_bool(is_nan(degrees)) \
			.override_failure_message("CombatData has no air_light_tilt_deg") \
			.is_false()
	assert_float(degrees).is_equal_approx(TILT_DEG, HAIR)
	assert_array(_load_v0().validate()).is_empty()


# The conversion: the data's degrees become rad in the configuration, at any tickrate.
func test_the_tilt_in_degrees_becomes_rad_in_the_configuration(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	assert_float(deg_to_rad(TILT_DEG)).is_equal_approx(TILT_RAD, 1e-12)
	var attack := _air_light(CombatConfig.create(_load_v0(), tickrate))
	if attack == null:
		return
	var tilt := MatrixRig.tilt_of(attack)
	assert_bool(is_nan(tilt)).override_failure_message("AttackConfig has no tilt").is_false()
	assert_float(tilt).is_equal_approx(TILT_RAD, 1e-9)


# Another tilt in the data is another tilt in the configuration: nothing is fixed in the code.
func test_the_configuration_follows_the_tilt_of_the_data() -> void:
	var data := _v0_copy()
	data.set(MatrixRig.TILT_DEG, 30.0)
	var attack := _air_light(CombatConfig.create(data, 60))
	if attack == null:
		return
	assert_float(MatrixRig.tilt_of(attack)).is_equal_approx(deg_to_rad(30.0), 1e-9)


# The strike that descends is the light with the tilt: its times in ticks at both rates, with the
# tie of 250 ms at 30 rounding up, its cost and its damage, and every other number of the light's
# configuration, found by reflection.
func test_the_strike_that_descends_has_every_number_of_the_light_but_the_tilt(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var combat := CombatConfig.create(_load_v0(), tickrate)
	var attack := _air_light(combat)
	if attack == null:
		return
	assert_int(attack.windup_ticks).is_equal(WINDUP_TICKS[tickrate])
	assert_int(attack.active_ticks).is_equal(ACTIVE_TICKS[tickrate])
	assert_int(attack.recovery_ticks).is_equal(RECOVERY_TICKS[tickrate])
	assert_float(attack.stamina_cost).is_equal_approx(LIGHT_COST, HAIR)
	assert_int(attack.damage).is_equal(LIGHT_DAMAGE)
	var light: AttackConfig = combat.attacks[LIGHT]
	for field: String in _fields(light):
		if field == String(MatrixRig.TILT):
			continue
		assert_that(attack.get(field)) \
				.override_failure_message("%s is %s, the light's is %s"
		% [field, attack.get(field), light.get(field)]) \
				.is_equal(light.get(field))


# Every move of the data keeps a flat blade: only the strike that descends has a tilt.
func test_every_other_move_has_no_tilt() -> void:
	var combat := CombatConfig.create(_load_v0(), 60)
	for move: StringName in combat.attacks:
		if move == AIR_LIGHT:
			continue
		var attack: AttackConfig = combat.attacks[move]
		var tilt := MatrixRig.tilt_of(attack)
		assert_bool(is_nan(tilt)).override_failure_message("AttackConfig has no tilt").is_false()
		assert_float(tilt).override_failure_message("%s has a tilt of %s" % [move, tilt]) \
				.is_equal_approx(0.0, HAIR)


# The data has no fourth move: the strike that descends is the light attack's data, found by the
# command (TASK-12.5 plan: CombatData.attack(AIR_LIGHT) returns light_attack).
func test_the_data_answers_the_strike_that_descends_with_the_light_attack() -> void:
	var command := MatrixRig.air_light_command()
	assert_str(String(command)).override_failure_message("FighterCommand has no AIR_LIGHT") \
			.is_equal(String(AIR_LIGHT))
	if command.is_empty():
		return
	var data := _v0_copy()
	assert_object(data.attack(command)).is_same(data.light_attack)


# Failure: an impossible tilt is rejected, and a message names its field, so the gate's print
# says which number to fix; at the limit, 0 passes and 90 does not.
func test_an_impossible_tilt_is_rejected_naming_its_field(
	degrees: float,
	_test_parameters := [[-1.0], [90.0], [135.0]],
) -> void:
	assert_array(IMPOSSIBLE_TILTS_DEG).contains([degrees])
	var data := _v0_copy()
	data.set(MatrixRig.TILT_DEG, degrees)
	assert_that(data.get(MatrixRig.TILT_DEG)) \
			.override_failure_message("%s is not a CombatData field" % MatrixRig.TILT_DEG) \
			.is_equal(degrees)
	var errors := data.validate()
	assert_array(errors).override_failure_message("a tilt of %s° must fail" % degrees) \
			.is_not_empty()
	_assert_some_message_names(errors, String(MatrixRig.TILT_DEG))


func test_a_possible_tilt_passes_the_data_check(
	degrees: float,
	_test_parameters := [[0.0], [30.0], [89.0]],
) -> void:
	assert_array(POSSIBLE_TILTS_DEG).contains([degrees])
	var data := _v0_copy()
	data.set(MatrixRig.TILT_DEG, degrees)
	assert_that(data.get(MatrixRig.TILT_DEG)) \
			.override_failure_message("%s is not a CombatData field" % MatrixRig.TILT_DEG) \
			.is_equal(degrees)
	assert_array(data.validate()).is_empty()
