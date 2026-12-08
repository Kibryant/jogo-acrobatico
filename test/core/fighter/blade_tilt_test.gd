# Criterion 1 of TASK-12.5, the geometry, and the active pose of criterion 10: the strike that
# descends as the core's own count (combate.md, "A matriz no tick": "A geometria", "A fatia do
# tick k", "O toque" and "O exemplo"; glossario.md, "Golpe que desce"; DEC-0061). The pivot is the
# centre of the ring, on the attacker's axis at the hand's height, 1,3 m above its feet; every
# blade of the light's arc goes down 45° about the horizontal axis through the pivot that crosses
# the blade at a right angle, so the hand, 0,6 m along the blade, is 0,42 m from the axis and
# 0,42 m below the pivot, the tip, 2,0 m along it, 1,41 m from the axis and 1,41 m below, and the
# arc sweeps a cone. The slice of the active tick k keeps the light's angles; it touches a target
# within 0,43 m of its capsule axis, the segment from 0,35 m to 1,45 m above its feet, counted
# exactly: within the slice's angles the blade that points at the target, in its own vertical
# plane, and outside them the nearer of the two edge blades. With no tilt the count is the
# light's. The tilt is the last argument of Blade.slice_distance, slice_touches and segment, read
# by reflection (test/core/fighter/matrix_rig.gd). The bounds are written by hand from the
# design; the trigonometry is marked as arithmetic.
extends GdUnitTestSuite

const MatrixRig := preload("res://test/core/fighter/matrix_rig.gd")
const MovementRig := preload("res://test/core/fighter/movement_rig.gd")

const LIGHT := &"light_attack" # glossario.md, "Golpe leve"

# combate.md, "A lâmina e o contato": "O leve no ar: o mesmo arco, inclinado 45° para baixo".
const TILT_DEG := 45.0
# combate.md, "A lâmina e o contato": "A mão: 0,6 m do eixo do corpo, a 1,3 m de altura"; "A ponta
# a 2,0 m do eixo"; "O toque": 0,35 + 0,08 = 0,43 m.
const HAND_OFFSET_M := 0.6
const HAND_HEIGHT_M := 1.3
const TIP_M := 2.0
const TOUCH_M := 0.43
# combate.md, "A matriz no tick": "A geometria": "A mão (0,6 m) fica a ≈ 0,42 m do eixo e 0,42 m
# abaixo do pivô; a ponta (2,0 m), a ≈ 1,41 m do eixo e 1,41 m abaixo". Arithmetic: 0,6 · cos 45°
# = 0,4243 and 2,0 · cos 45° = 1,4142, the same down as out.
const HAND_OUT_M := 0.42
const TIP_OUT_M := 1.41
const HAND_OUT_EXACT_M := 0.42426406871 # 0,6 / √2, arithmetic
const TIP_OUT_EXACT_M := 1.41421356237 # 2,0 / √2, arithmetic
const DESIGN_ROUNDING_M := 0.006 # the design rounds 0,4243 and 1,4142 to the centimetre
# combate.md, "O leve no tick": "O arco do leve": -60° to +60°, 20° per active tick at 60 and 40°
# at 30; "A matriz no tick": "A fatia do tick k": "os ângulos do leve".
const ACTIVE_TICKS: Dictionary[int, int] = { 30: 3, 60: 6 }

# combate.md, "A matriz no tick": "O exemplo": "os pés de quem bate a 1,5 m do chão, e o alvo em
# pé no chão. Pega com o eixo do alvo de 0,75 a 1,84 m do eixo de quem bate (exatos 0,742 e
# 1,844), em qualquer ângulo do arco". The TASK-12.5 plan places the probes with a margin: touched
# at 0,75 and 1,84, missed at 0,73 and 1,86, at 0°, ±40° and ±60° of the swing.
const FEET_1_5_M := 1.5
const NEAR_TOUCH_AT_1_5_M := 0.75
const NEAR_MISS_AT_1_5_M := 0.73
const FAR_TOUCH_M := 1.84
const FAR_MISS_M := 1.86
const ARC_ANGLES_DEG: Array[float] = [0.0, 40.0, -40.0, 60.0, -60.0]
# "Com os pés a 1,2 m, pega de 0,45 a 1,84 m (exato 0,442)": touched at 0,45, missed at 0,43.
const FEET_1_2_M := 1.2
const NEAR_TOUCH_AT_1_2_M := 0.45
const NEAR_MISS_AT_1_2_M := 0.43
# "Com os pés no chão, dos corpos encostados (0,70 m) a 1,55 m (exato 1,558; a conta toca desde
# 0, com 5,7 mm de sobra)": touched at 0 and at 1,55, missed at 1,57.
const ON_THE_FLOOR_M := 0.0
const TOUCHING_BODIES_M := 0.70
const FLOOR_FAR_TOUCH_M := 1.55
const FLOOR_FAR_MISS_M := 1.57
# "Com os pés a 1,99 m ou mais acima dos do alvo (exato 1,994), não pega ninguém em pé": at 2,0 m
# nothing is touched; at 1,98 m, 14 mm inside, a target under the tip, 1,41 m away, still is.
const FEET_TOO_HIGH_M := 2.0
const FEET_JUST_LOW_ENOUGH_M := 1.98
# "Um alvo à frente a 1,4 m é tocado no 3º tick ativo [...]: a lâmina de 0° cruza o eixo dele a
# 1,40 m". Arithmetic for the slices before it: the 2nd ends on the blade at -20°, whose vertical
# plane passes 1,4 · sin 20° = 0,479 m beside the target's axis, beyond the touch.
const AHEAD_M := 1.4
const THIRD_SLICE := 3
const BESIDE_THE_MINUS_20_BLADE_M := 0.4788 # 1,4 · sin 20°, arithmetic
# "O arco plano passaria 1,0 m acima da cabeça dele, a 1,35 m do topo do eixo da cápsula": the
# flat blade is 1,5 + 1,3 = 2,8 m above the target's feet, and the axis' top is at 1,45 m.
const FLAT_ARC_ABOVE_THE_AXIS_M := 1.35
# Distances by hand, in the vertical plane of the blade that points at the target, with the feet
# 1,5 m up: the blade is the line from the pivot going 45° down, so a point d m out and y m above
# the target's feet is |d + y - 2,8| / √2 from it. The axis' top, at 1,45 m, 1,0 m out is
# 0,35 / √2 = 0,2475 m from the blade; 2,0 m out, beyond the tip, whose height of 1,3858 m is
# within the axis, the distance is the horizontal one, 2,0 - 1,4142 = 0,5858 m.
const DISTANCE_AT_1_0_M := 0.24749 # 0,35 / √2, arithmetic
const DISTANCE_AT_2_0_M := 0.58579 # 2,0 - 2,0 / √2, arithmetic

const DISTANCE_HAIR := 1e-4 # 0,1 mm: the slack of the distances written by hand
const POINT_HAIR := 1e-5 # a Vector3 holds 32-bit floats
const ELSEWHERE := Vector3(3.0, 0.5, -2.0) # any other feet: a translation, not a design number
const TURNED := 1.1 # rad: any other swing yaw, not a design number


func _combat(tickrate: int) -> CombatConfig:
	return MatrixRig.load_combat(tickrate)


func _config(tickrate: int) -> MovementConfig:
	return MovementRig.load_config(tickrate)


func _tilt() -> float:
	return deg_to_rad(TILT_DEG)


# The arc of the strike that descends is the light's (combate.md, "A matriz no tick": "A fatia do
# tick k"): the slices are read from the strike's own configuration once it exists, and from the
# light's until then.
func _arc(combat: CombatConfig) -> AttackConfig:
	var air_light := MatrixRig.air_light_of(combat)
	if air_light != null:
		return air_light
	return combat.attacks[LIGHT]


# The horizontal direction at an angle, in degrees: yaw 0 looks down -Z and a positive angle
# turns left, like the yaw.
static func _dir(angle_deg: float) -> Vector3:
	return Basis(Vector3.UP, deg_to_rad(angle_deg)) * Vector3.FORWARD


func _assert_the_blade_takes_the_tilt() -> bool:
	var takes := MatrixRig.slices_take_tilt()
	assert_bool(takes) \
			.override_failure_message("Blade.slice_distance and slice_touches take no tilt yet") \
			.is_true()
	return takes


# The slices of the whole active window that touch a target standing `distance` m from the
# attacker's axis, at `angle_deg` of the swing, whose feet are `below` m under the attacker's.
func _touching_slices(
	below: float,
	distance: float,
	angle_deg: float,
	tickrate: int,
	feet := Vector3.ZERO,
	swing_yaw := 0.0,
) -> Array[int]:
	var combat := _combat(tickrate)
	var config := _config(tickrate)
	var arc := _arc(combat)
	var out := Basis(Vector3.UP, swing_yaw) * _dir(angle_deg) * distance
	var target := feet + out - Vector3.UP * below
	var touching: Array[int] = []
	for k: int in range(1, ACTIVE_TICKS[tickrate] + 1):
		var slice := Blade.slice_of(arc, k)
		var verdict := MatrixRig.slice_touches(
			feet,
			swing_yaw,
			slice.x,
			slice.y,
			target,
			combat,
			config,
			_tilt(),
		)
		if verdict == MatrixRig.YES:
			touching.append(k)
	return touching


func _assert_touched(below: float, distance: float, angle_deg: float, tickrate: int) -> void:
	var message := "feet %.2f m up, target %.2f m away at %.0f° (%d ticks): no slice touches" % [
		below,
		distance,
		angle_deg,
		tickrate,
	]
	assert_array(_touching_slices(below, distance, angle_deg, tickrate)) \
			.override_failure_message(message) \
			.is_not_empty()


func _assert_missed(below: float, distance: float, angle_deg: float, tickrate: int) -> void:
	var touching := _touching_slices(below, distance, angle_deg, tickrate)
	var message := "feet %.2f m up, target %.2f m away at %.0f° (%d ticks): slices %s touch" % [
		below,
		distance,
		angle_deg,
		tickrate,
		touching,
	]
	assert_array(touching).override_failure_message(message).is_empty()


# The distance of the slice of tick k at 60 ticks to a target dead ahead, `distance` m away and
# `below` m under the attacker's feet.
func _distance_ahead(k: int, below: float, distance: float) -> float:
	var combat := _combat(60)
	var slice := Blade.slice_of(_arc(combat), k)
	return MatrixRig.slice_distance(
		Vector3.ZERO,
		0.0,
		slice.x,
		slice.y,
		Vector3(0.0, -below, -distance),
		combat,
		_config(60),
		_tilt(),
	)


# The conversion of the one new number: 45° are pi / 4 rad, and the hand and the tip of a blade
# 45° down are the same distance out as down, 0,6 / √2 and 2,0 / √2, the design's 0,42 and 1,41.
func test_the_design_rounds_the_hand_and_the_tip_of_a_blade_45_degrees_down() -> void:
	assert_float(_tilt()).is_equal_approx(PI / 4.0, 1e-12)
	assert_float(HAND_OFFSET_M * cos(_tilt())).is_equal_approx(HAND_OUT_EXACT_M, 1e-9)
	assert_float(TIP_M * cos(_tilt())).is_equal_approx(TIP_OUT_EXACT_M, 1e-9)
	assert_float(HAND_OUT_EXACT_M).is_equal_approx(HAND_OUT_M, DESIGN_ROUNDING_M)
	assert_float(TIP_OUT_EXACT_M).is_equal_approx(TIP_OUT_M, DESIGN_ROUNDING_M)


# The tilted blade (criterion 10: in the active the sword lies where the rule measures, on
# Blade.segment with the tilt): the hand 0,42 m from the axis and 0,42 m below the pivot, the tip
# 1,41 m from it and 1,41 m below, along the swing's yaw plus theta, from any feet.
func test_the_tilted_segment_runs_from_the_hand_to_the_tip_45_degrees_below_the_pivot(
	yaw_deg: float,
	theta_deg: float,
	_test_parameters := [[0.0, 0.0], [0.0, -60.0], [0.0, 60.0], [63.0, 20.0], [-110.0, -40.0]],
) -> void:
	var takes := MatrixRig.segment_takes_tilt()
	assert_bool(takes).override_failure_message("Blade.segment takes no tilt yet").is_true()
	if not takes:
		return
	var combat := _combat(60)
	for feet: Vector3 in [Vector3.ZERO, ELSEWHERE]:
		var blade := MatrixRig.segment(
			feet,
			deg_to_rad(yaw_deg),
			deg_to_rad(theta_deg),
			combat,
			_tilt(),
		)
		assert_int(blade.size()).is_equal(2)
		if blade.size() != 2:
			return
		var along := _dir(yaw_deg + theta_deg)
		var pivot := feet + Vector3.UP * HAND_HEIGHT_M
		var hand := pivot + along * HAND_OUT_EXACT_M - Vector3.UP * HAND_OUT_EXACT_M
		var tip := pivot + along * TIP_OUT_EXACT_M - Vector3.UP * TIP_OUT_EXACT_M
		var where := "yaw %.0f°, theta %.0f°, feet %s" % [yaw_deg, theta_deg, feet]
		assert_vector(blade[0]).override_failure_message("the hand, %s: %s" % [where, blade[0]]) \
				.is_equal_approx(hand, Vector3.ONE * POINT_HAIR)
		assert_vector(blade[1]).override_failure_message("the tip, %s: %s" % [where, blade[1]]) \
				.is_equal_approx(tip, Vector3.ONE * POINT_HAIR)


# With no tilt the segment is the light's own, the flat blade at the hand's height.
func test_with_no_tilt_the_segment_is_the_flat_blade() -> void:
	var takes := MatrixRig.segment_takes_tilt()
	assert_bool(takes).override_failure_message("Blade.segment takes no tilt yet").is_true()
	if not takes:
		return
	var combat := _combat(60)
	for theta_deg: float in [-60.0, 0.0, 35.0]:
		var flat := Blade.segment(ELSEWHERE, TURNED, deg_to_rad(theta_deg), combat)
		var untilted := MatrixRig.segment(ELSEWHERE, TURNED, deg_to_rad(theta_deg), combat, 0.0)
		assert_int(untilted.size()).is_equal(2)
		if untilted.size() != 2:
			return
		assert_vector(untilted[0]).is_equal_approx(flat[0], Vector3.ONE * POINT_HAIR)
		assert_vector(untilted[1]).is_equal_approx(flat[1], Vector3.ONE * POINT_HAIR)


# Criterion 1, the example: with the attacker's feet 1,5 m above the target's, the cone touches a
# standing target from 0,75 to 1,84 m and misses it at 0,73 and at 1,86 m, at any angle of the
# arc; at 30 ticks the three slices of 40° sweep the same cone.
func test_from_1_5_m_up_the_cone_touches_a_standing_target_from_0_75_to_1_84_m(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	if not _assert_the_blade_takes_the_tilt():
		return
	for angle_deg: float in ARC_ANGLES_DEG:
		_assert_touched(FEET_1_5_M, NEAR_TOUCH_AT_1_5_M, angle_deg, tickrate)
		_assert_touched(FEET_1_5_M, FAR_TOUCH_M, angle_deg, tickrate)
		_assert_missed(FEET_1_5_M, NEAR_MISS_AT_1_5_M, angle_deg, tickrate)
		_assert_missed(FEET_1_5_M, FAR_MISS_M, angle_deg, tickrate)


# Limit: with the feet 1,2 m up, the near end comes in to 0,45 m (missed at 0,43) and the far end
# stays at 1,84 m.
func test_from_1_2_m_up_the_cone_touches_from_0_45_to_1_84_m(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	if not _assert_the_blade_takes_the_tilt():
		return
	for angle_deg: float in ARC_ANGLES_DEG:
		_assert_touched(FEET_1_2_M, NEAR_TOUCH_AT_1_2_M, angle_deg, tickrate)
		_assert_touched(FEET_1_2_M, FAR_TOUCH_M, angle_deg, tickrate)
		_assert_missed(FEET_1_2_M, NEAR_MISS_AT_1_2_M, angle_deg, tickrate)
		_assert_missed(FEET_1_2_M, FAR_MISS_M, angle_deg, tickrate)


# Limit: with both on the same floor, the tilted arc touches from the bodies in contact, and from
# the attacker's own axis by the count, to 1,55 m, and misses at 1,57 m: the price of landing
# with the strike that descends (combate.md, "Pousar não corta": "pousado, o golpe inclinado pega
# dos corpos encostados (0,70 m) a 1,55 m, contra os 0,70 a 2,43 m do leve plano").
func test_on_the_same_floor_the_cone_touches_from_the_axis_to_1_55_m(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	if not _assert_the_blade_takes_the_tilt():
		return
	_assert_touched(ON_THE_FLOOR_M, 0.0, 0.0, tickrate)
	for angle_deg: float in ARC_ANGLES_DEG:
		_assert_touched(ON_THE_FLOOR_M, TOUCHING_BODIES_M, angle_deg, tickrate)
		_assert_touched(ON_THE_FLOOR_M, FLOOR_FAR_TOUCH_M, angle_deg, tickrate)
		_assert_missed(ON_THE_FLOOR_M, FLOOR_FAR_MISS_M, angle_deg, tickrate)


# None: with the feet 2,0 m above the target's, the tip passes more than 0,43 m over the axis'
# top and nobody standing is touched, wherever they stand; 2 cm lower, a target under the tip is.
func test_from_2_m_up_the_cone_touches_nobody_standing() -> void:
	if not _assert_the_blade_takes_the_tilt():
		return
	for distance: float in [0.0, 0.42, 1.0, TIP_OUT_M, 1.8, 2.4]:
		for angle_deg: float in ARC_ANGLES_DEG:
			_assert_missed(FEET_TOO_HIGH_M, distance, angle_deg, 60)
	_assert_touched(FEET_JUST_LOW_ENOUGH_M, TIP_OUT_M, 0.0, 60)


# Failure: outside the arc nobody is touched, behind the attacker or beside it, at the distances
# the arc reaches.
func test_a_target_behind_or_beside_the_attacker_is_never_touched_by_the_cone() -> void:
	if not _assert_the_blade_takes_the_tilt():
		return
	for angle_deg: float in [180.0, 110.0, -110.0]:
		_assert_missed(FEET_1_5_M, 1.3, angle_deg, 60)
		_assert_missed(FEET_1_2_M, 1.3, angle_deg, 60)


# Criterion 1, the example's ticks: from 1,5 m up, a target 1,4 m dead ahead is first touched by
# the third slice, whose last blade, at 0°, crosses its axis: the first two slices pass beside it.
# The count is exact, with the distances written by hand.
func test_a_target_1_4_m_ahead_is_first_touched_by_the_third_slice() -> void:
	if not _assert_the_blade_takes_the_tilt():
		return
	assert_array(_touching_slices(FEET_1_5_M, AHEAD_M, 0.0, 60)).contains([THIRD_SLICE])
	assert_array(_touching_slices(FEET_1_5_M, AHEAD_M, 0.0, 60)).not_contains([1, 2])
	assert_float(_distance_ahead(THIRD_SLICE, FEET_1_5_M, AHEAD_M)).is_equal_approx(
		0.0,
		DISTANCE_HAIR,
	)
	assert_float(_distance_ahead(THIRD_SLICE - 1, FEET_1_5_M, AHEAD_M)).is_greater_equal(
		BESIDE_THE_MINUS_20_BLADE_M - DISTANCE_HAIR
	)
	assert_float(_distance_ahead(THIRD_SLICE, FEET_1_5_M, 1.0)).is_equal_approx(
		DISTANCE_AT_1_0_M,
		DISTANCE_HAIR,
	)
	assert_float(_distance_ahead(THIRD_SLICE, FEET_1_5_M, 2.0)).is_equal_approx(
		DISTANCE_AT_2_0_M,
		DISTANCE_HAIR,
	)


# The cone moves with the feet and turns with the swing's yaw: the same bounds from other feet,
# along another yaw.
func test_the_cone_moves_with_the_feet_and_turns_with_the_swing_yaw() -> void:
	if not _assert_the_blade_takes_the_tilt():
		return
	for angle_deg: float in ARC_ANGLES_DEG:
		var near := _touching_slices(
			FEET_1_5_M,
			NEAR_TOUCH_AT_1_5_M,
			angle_deg,
			60,
			ELSEWHERE,
			TURNED,
		)
		var far := _touching_slices(FEET_1_5_M, FAR_MISS_M, angle_deg, 60, ELSEWHERE, TURNED)
		assert_array(near).override_failure_message("at %.0f°: no touch" % angle_deg).is_not_empty()
		assert_array(far).override_failure_message("at %.0f°: %s touch" % [angle_deg, far]) \
				.is_empty()


# With no tilt, the count is the light's: the same distance and the same verdict as the functions
# without the tilt, for a target the flat arc touches, one it misses, and the one 1,5 m below it,
# which the flat arc passes 1,35 m above.
func test_with_no_tilt_the_count_is_the_lights() -> void:
	if not _assert_the_blade_takes_the_tilt():
		return
	var combat := _combat(60)
	var config := _config(60)
	var targets: Array[Vector3] = [
		Vector3(0.0, 0.0, -2.0),
		Vector3(0.0, 0.0, -2.5),
		Vector3(0.3, 0.2, -1.0),
		Vector3(-1.2, -0.4, -1.2),
		Vector3(0.0, -FEET_1_5_M, -AHEAD_M),
	]
	for k: int in range(1, ACTIVE_TICKS[60] + 1):
		var slice := Blade.slice_of(combat.attacks[LIGHT], k)
		for target: Vector3 in targets:
			var flat := Blade.slice_distance(
				ELSEWHERE,
				TURNED,
				slice.x,
				slice.y,
				ELSEWHERE + Basis(Vector3.UP, TURNED) * target,
				combat,
				config,
			)
			var untilted := MatrixRig.slice_distance(
				ELSEWHERE,
				TURNED,
				slice.x,
				slice.y,
				ELSEWHERE + Basis(Vector3.UP, TURNED) * target,
				combat,
				config,
				0.0,
			)
			var message := "slice %d, target %s: %.5f m with tilt 0, %.5f m flat" % [
				k,
				target,
				untilted,
				flat,
			]
			assert_float(untilted).override_failure_message(message).is_equal_approx(
				flat,
				DISTANCE_HAIR,
			)
	var third := Blade.slice_of(combat.attacks[LIGHT], THIRD_SLICE)
	var below := Vector3(0.0, -FEET_1_5_M, -AHEAD_M)
	var above := MatrixRig.slice_distance(
		Vector3.ZERO,
		0.0,
		third.x,
		third.y,
		below,
		combat,
		config,
		0.0,
	)
	assert_float(above).is_equal_approx(FLAT_ARC_ABOVE_THE_AXIS_M, DISTANCE_HAIR)
	assert_float(above).is_greater(TOUCH_M)
