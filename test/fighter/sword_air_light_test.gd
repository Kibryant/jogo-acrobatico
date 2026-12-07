# Criterion 10 of TASK-12.5, the part a test can read through a public interface: the block
# sword's pose in the strike that descends (visual-e-audio.md, "O golpe que desce na tela": "A
# espada no golpe que desce"; F-139; DEC-0030 §4). The pose is a function of the displayed state
# and tick (Sword.pose), as in test/fighter/sword_test.gd. In the active the hand and the blade
# lie where the rule measures, at the end of the tick's slice, with the tilt (Blade.segment), in
# vermilion; on the last tick of the windup the hand is at -80° of the swing, 0,42 m from the
# axis and 0,42 m below the 1,3 m of the hand's height, and the blade points to -150°, 45° below
# the plane, with no colour; the recovery brings it back to the light's rest. The trail on the
# cone and the flash are drawn by the cues in a scene and are judged in play. The new names are
# read by reflection (test/core/fighter/matrix_rig.gd).
extends GdUnitTestSuite

const MatrixRig := preload("res://test/core/fighter/matrix_rig.gd")

const AIR_LIGHT := &"air_light" # glossario.md, "Golpe que desce"
const SINCE := 2000 # any tick: the pose reads the gap to the stamp
# combate.md, "A lâmina e o contato": "O leve no ar: o mesmo arco, inclinado 45° para baixo".
const TILT_DEG := 45.0
# visual-e-audio.md, "A espada no golpe que desce": "a mão a −80°, a 0,42 m do eixo e 0,42 m
# abaixo dos 1,3 m, e a lâmina a −150°, 45° abaixo do plano".
const WINDUP_HAND_DEG := -80.0
const WINDUP_HAND_OUT_M := 0.42
const WINDUP_HAND_BELOW_M := 0.42
const HAND_HEIGHT_M := 1.3
const WINDUP_BLADE_DEG := -150.0
const WINDUP_BLADE_DOWN_DEG := 45.0
const BLADE_LENGTH_M := 1.4 # combate.md, "A lâmina e o contato": "Comprimento da lâmina"
const HAIR := 1e-4 # m: the pose's floats against the rule's
const DESIGN_ROUNDING_M := 0.01 # the design gives the hand to the centimetre
const ONE_DEGREE := 1.0 # the slack of a direction given in whole degrees


func _combat() -> CombatConfig:
	return MatrixRig.load_combat(60)


# The strike that descends of the configuration, or null with the case failed while it does not
# exist: the sword cannot pose a move the combat does not have.
func _strike(combat: CombatConfig) -> AttackConfig:
	var attack := MatrixRig.air_light_of(combat)
	assert_object(attack).override_failure_message("CombatConfig.attacks has no %s" % AIR_LIGHT) \
			.is_not_null()
	return attack


func _striking(action: FighterState.Action, yaw: float) -> FighterState:
	var state := FighterState.new()
	state.action = action
	state.action_since = SINCE
	state.action_move = AIR_LIGHT
	state.action_yaw = yaw
	state.facing_yaw = yaw
	return state


# The horizontal direction at an angle, in degrees, from a yaw in rad: yaw 0 looks down -Z and a
# positive angle turns left.
static func _dir(yaw: float, angle_deg: float) -> Vector3:
	return Basis(Vector3.UP, yaw + deg_to_rad(angle_deg)) * Vector3.FORWARD


# In the active, the k-th tick's pose is the rule's tilted blade at the end of the k-th slice:
# the hand and the tip where Blade.segment puts them with the tilt, and the blade wears the
# vermilion.
func test_in_the_active_the_sword_is_the_rules_tilted_blade_at_the_end_of_the_ticks_slice(
	yaw: float,
	_test_parameters := [[0.0], [1.2], [-2.5]],
) -> void:
	var combat := _combat()
	var strike := _strike(combat)
	if strike == null:
		return
	var takes := MatrixRig.segment_takes_tilt()
	assert_bool(takes).override_failure_message("Blade.segment takes no tilt yet").is_true()
	if not takes:
		return
	var state := _striking(FighterState.Action.ACTIVE, yaw)
	for k: int in range(1, strike.active_ticks + 1):
		var pose := Sword.pose(state, SINCE + k - 1, combat)
		var theta := Blade.slice_of(strike, k).y
		var blade := MatrixRig.segment(Vector3.ZERO, yaw, theta, combat, deg_to_rad(TILT_DEG))
		var where := "tick %d of the active at yaw %.2f" % [k, yaw]
		assert_vector(pose.origin).override_failure_message("the hand, %s: %s"
		% [where, pose.origin]) \
				.is_equal_approx(blade[0], Vector3.ONE * HAIR)
		var tip := Sword.tip_of(pose, combat)
		assert_vector(tip).override_failure_message("the tip, %s: %s" % [where, tip]) \
				.is_equal_approx(blade[1], Vector3.ONE * HAIR)
	assert_bool(Sword.lit(state)).is_true()


# On the last tick of the windup the pose is already on the cone: the hand at -80° of the swing,
# 0,42 m out and 0,42 m below the hand's height, the blade pointing to -150° and 45° down, with
# no colour.
func test_the_windup_ends_with_the_blade_back_and_45_degrees_below_the_hand(
	yaw: float,
	_test_parameters := [[0.0], [1.2]],
) -> void:
	var combat := _combat()
	var strike := _strike(combat)
	if strike == null:
		return
	var windup := _striking(FighterState.Action.WINDUP, yaw)
	assert_bool(Sword.lit(windup)).is_false()
	var back := Sword.pose(windup, SINCE + strike.windup_ticks - 1, combat)
	var hand := back.origin
	var out := Vector3(hand.x, 0.0, hand.z)
	assert_float(out.length()).override_failure_message("the hand is %.3f m out" % out.length()) \
			.is_equal_approx(WINDUP_HAND_OUT_M, DESIGN_ROUNDING_M)
	assert_float(HAND_HEIGHT_M - hand.y) \
			.override_failure_message("the hand is %.3f m up" % hand.y) \
			.is_equal_approx(WINDUP_HAND_BELOW_M, DESIGN_ROUNDING_M)
	var hand_off := rad_to_deg(out.normalized().angle_to(_dir(yaw, WINDUP_HAND_DEG)))
	assert_float(hand_off).override_failure_message("the hand is %.2f° off -80°" % hand_off) \
			.is_less(ONE_DEGREE)
	var blade := Sword.tip_of(back, combat) - hand
	assert_float(blade.length()).is_equal_approx(BLADE_LENGTH_M, HAIR)
	var down := deg_to_rad(WINDUP_BLADE_DOWN_DEG)
	var expected := _dir(yaw, WINDUP_BLADE_DEG) * cos(down) - Vector3.UP * sin(down)
	var blade_off := rad_to_deg(blade.normalized().angle_to(expected))
	var message := "the blade points %s, %.2f° off -150° and 45° down" % [
		blade.normalized(),
		blade_off,
	]
	assert_float(blade_off).override_failure_message(message).is_less(ONE_DEGREE)


# The recovery brings the sword back to the light's rest: its last tick is the pose of a fighter
# with no action, and it wears no colour.
func test_the_recovery_brings_the_sword_back_to_rest() -> void:
	var combat := _combat()
	var strike := _strike(combat)
	if strike == null:
		return
	var rest := Sword.pose(FighterState.new(), SINCE, combat)
	var recovery := _striking(FighterState.Action.RECOVERY, 0.0)
	assert_bool(Sword.lit(recovery)).is_false()
	var done := Sword.pose(recovery, SINCE + strike.recovery_ticks - 1, combat)
	assert_vector(done.origin).is_equal_approx(rest.origin, Vector3.ONE * HAIR)
	assert_vector(Sword.tip_of(done, combat)).is_equal_approx(
		Sword.tip_of(rest, combat),
		Vector3.ONE * HAIR,
	)


# The same state and tick give the same pose: nothing of the sword is kept between two calls, as
# after a rollback.
func test_the_pose_of_the_strike_is_a_function_of_the_state_and_the_tick() -> void:
	var combat := _combat()
	var strike := _strike(combat)
	if strike == null:
		return
	var state := _striking(FighterState.Action.WINDUP, 0.7)
	var first := Sword.pose(state, SINCE + 5, combat)
	Sword.pose(state, SINCE + 12, combat)
	assert_bool(Sword.pose(state, SINCE + 5, combat).is_equal_approx(first)).is_true()
