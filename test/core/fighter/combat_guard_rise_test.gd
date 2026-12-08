# TASK-12.6, review round 2: whether the guard in progress rose from rest, as the core tells it
# (Combat.guard_raised_from_rest), the question the guard's sound asks (visual-e-audio.md, "O som na
# tela": "Bloqueio, a guarda subindo"). A guard raised from rest rose, on every tick it lasts, the
# rise and after it; one the core puts back up at once after a blockstun with the button still held
# did not (combate.md, "O tranco no tick": "Depois do blockstun, com o botão ainda segurado, a
# guarda já está alta, sem subir de novo"), until the button goes up and down again; after a hitstun
# with the button held the guard rises from rest, since it was down. Through the public interface
# of core/fighter, with GuardRigs and a TickPhoto taken by hand on every tick (Duel), on the
# geometry of the block's suite (test/core/fighter/combat_block_test.gd): the target 0,5 m dead
# ahead of the attacker, looking back at it, so the light touches it on its first active tick.
# Every number comes from docs/design, cited by section; ticks by hand from the ms, nearest tick
# with ties up.
extends GdUnitTestSuite

const GuardRig := preload("res://test/core/fighter/guard_rig.gd")
const MovementRig := preload("res://test/core/fighter/movement_rig.gd")
const Duel := preload("res://test/core/fighter/duel.gd")

const FIRST_TICK := 1000 # any tick: the rules read stamps, not counts (visao-geral.md)
const TARGET := &"A"
const ATTACKER := &"B"

# combate.md, "Os golpes e as defesas", the row "Golpe leve": a windup of 250 ms (DEC-0052), by hand
# 15 ticks at 60 and 8 at 30.
const WINDUP_TICKS: Dictionary[int, int] = { 30: 8, 60: 15 }
# combate.md, "O bloqueio, a guarda andando e a stamina": the guard rises in 100 ms, 6 ticks at 60
# and 3 at 30.
const GUARD_RAISE_TICKS: Dictionary[int, int] = { 30: 3, 60: 6 }
# combate.md, "O tranco e a vantagem": "Leve acerta: 400 ms, 24 ticks"; "Leve bloqueado: 250 ms,
# 15 ticks"; by hand 12 and 8 at 30 (250 ms the tie of 7.5 that goes up). "O hitstop e o tremor":
# "Leve acerta: 67 ms, 4 ticks"; "Leve bloqueado: 33 ms, 2 ticks"; by hand 2 and 1 at 30. A stun
# ends at contact + stun + hitstop (combate.md, "O tranco no tick").
const HITSTUN_TICKS: Dictionary[int, int] = { 30: 12, 60: 24 }
const BLOCKSTUN_TICKS: Dictionary[int, int] = { 30: 8, 60: 15 }
const HITSTOP_HIT_TICKS: Dictionary[int, int] = { 30: 2, 60: 4 }
const HITSTOP_BLOCK_TICKS: Dictionary[int, int] = { 30: 1, 60: 2 }

# The target 0,5 m dead ahead of the attacker, which looks down -Z: the blade is inside its body on
# every active tick, so the contact is the first active tick, the windup's ticks after the press
# (combat_block_test.gd, PARKED). Looking back at the attacker, yaw pi, the attacker is in front.
const PARKED := Vector3(0.0, 0.0, -0.5)
const FACING_THE_ATTACKER := PI
# The light pressed 10 ticks after the hold began: the guard is up for the contact at both rates.
const PRESS_AFTER_HOLD := 10
const SPARE_TICKS := 6 # ticks a run keeps going past the last event: arithmetic


func _fighter(
	name: StringName,
	tickrate: int,
	feet: Vector3,
	yaw: float,
	combat: CombatConfig,
) -> GuardRig:
	return GuardRig.new(name, MovementRig.load_config(tickrate), combat, FIRST_TICK, feet, yaw)


# The camera's yaw that sends the swing along `swing` (combate.md, "A espada na mira"; DEC-0057).
func _camera_for_swing(swing: float, tickrate: int, combat: CombatConfig) -> float:
	var shoulder := MovementRig.load_config(tickrate).aim_side
	return swing + asin(shoulder / combat.attacks[FighterCommand.LIGHT_ATTACK].aim_convergence)


func _presser(presses: PackedInt32Array, yaw: float) -> Callable:
	return func(tick: int) -> TickInput:
		if presses.has(tick):
			return GuardRig.press_light(Vector2.ZERO, yaw)
		return GuardRig.idle(yaw)


# A script that holds the guard on every tick from `from` to `to`, inclusive, but the ticks of
# `up`, on which the button is up, the camera on yaw, pressing nothing.
func _guarder(from: int, to: int, up: PackedInt32Array, yaw: float) -> Callable:
	return func(tick: int) -> TickInput:
		var input := GuardRig.idle(yaw)
		input.guard = tick >= from and tick <= to and not up.has(tick)
		return input


# The target parked before the attacker with its own script, index 0, and the attacker pressing
# the light on `presses`, index 1.
func _duel(tickrate: int, target_script: Callable, presses: PackedInt32Array) -> Duel:
	var combat := GuardRig.load_combat(tickrate)
	var duel := Duel.new()
	duel.add(_fighter(TARGET, tickrate, PARKED, FACING_THE_ATTACKER, combat), target_script)
	duel.add(
		_fighter(ATTACKER, tickrate, Vector3.ZERO, 0.0, combat),
		_presser(presses, _camera_for_swing(0.0, tickrate, combat)),
	)
	return duel


# The target's combat output on tick, with the answer of the function and the line for a failure.
func _target_at(duel: Duel, tick: int) -> FighterState:
	var row := duel.row_at(tick)
	assert_object(row).override_failure_message("tick %d was not run" % tick).is_not_null()
	return row.fought[0] if row != null else FighterState.new()


func _line(tick: int, state: FighterState) -> String:
	return "tick %d: %s since %d, stun_until %d" % [
		tick,
		FighterState.Action.find_key(state.action),
		state.action_since,
		state.stun_until_tick,
	]


# Out of the guard there is no rise to tell: at rest, in a swing or in any stun, false.
func test_out_of_the_guard_no_guard_rose() -> void:
	var combat := GuardRig.load_combat(60)
	for action: FighterState.Action in [
		FighterState.Action.NONE,
		FighterState.Action.WINDUP,
		FighterState.Action.HITSTUN,
		FighterState.Action.BLOCKSTUN,
		FighterState.Action.PARRY,
	]:
		var state := FighterState.new()
		state.action = action
		state.action_since = FIRST_TICK
		assert_bool(Combat.guard_raised_from_rest(state, combat)) \
				.override_failure_message("action %d" % action).is_false()


# The button held from rest: the guard is BLOCK from the tick the hold began, and it rose, through
# its rise and after it, while the button stays down.
func test_a_guard_held_from_rest_rose_on_every_tick_it_lasts(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var last := FIRST_TICK + 3 * GUARD_RAISE_TICKS[tickrate]
	var duel := _duel(
		tickrate,
		_guarder(FIRST_TICK, last, PackedInt32Array(), FACING_THE_ATTACKER),
		PackedInt32Array(),
	)
	duel.run_through(last)
	var combat := duel.fighter(0).combat
	for tick: int in range(FIRST_TICK, last + 1):
		var state := _target_at(duel, tick)
		assert_int(state.action).override_failure_message(_line(tick, state)).is_equal(
			FighterState.Action.BLOCK
		)
		assert_int(state.action_since).override_failure_message(_line(tick, state)).is_equal(
			FIRST_TICK
		)
		assert_bool(Combat.guard_raised_from_rest(state, combat)) \
				.override_failure_message(_line(tick, state)).is_true()


# A light blocked with the button held through it: the guard rose before; the blockstun is no
# guard; on the stun's end the core puts the guard back up at once, and that guard did not rise, on
# that tick and while the button stays down.
func test_after_a_blockstun_with_the_button_held_the_guard_did_not_rise(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var press := FIRST_TICK + PRESS_AFTER_HOLD
	var contact := press + WINDUP_TICKS[tickrate]
	var ends := contact + BLOCKSTUN_TICKS[tickrate] + HITSTOP_BLOCK_TICKS[tickrate]
	var last := ends + 3 * GUARD_RAISE_TICKS[tickrate]
	var duel := _duel(
		tickrate,
		_guarder(FIRST_TICK, last, PackedInt32Array(), FACING_THE_ATTACKER),
		PackedInt32Array([press]),
	)
	duel.run_through(last)
	var combat := duel.fighter(0).combat
	var before := _target_at(duel, contact)
	assert_bool(Combat.guard_raised_from_rest(before, combat)) \
			.override_failure_message(_line(contact, before)).is_true()
	var stunned := _target_at(duel, ends - 1)
	assert_int(stunned.action).override_failure_message(_line(ends - 1, stunned)).is_equal(
		FighterState.Action.BLOCKSTUN
	)
	assert_bool(Combat.guard_raised_from_rest(stunned, combat)).is_false()
	for tick: int in range(ends, last + 1):
		var state := _target_at(duel, tick)
		assert_int(state.action).override_failure_message(_line(tick, state)).is_equal(
			FighterState.Action.BLOCK
		)
		assert_bool(Combat.guard_raised_from_rest(state, combat)) \
				.override_failure_message(_line(tick, state)).is_false()


# The guard put back up after the blockstun, then the button up for one tick and down again: the
# guard drops and rises from rest, from the tick the button went down again.
func test_released_and_held_again_after_the_blockstun_the_guard_rises(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var press := FIRST_TICK + PRESS_AFTER_HOLD
	var contact := press + WINDUP_TICKS[tickrate]
	var ends := contact + BLOCKSTUN_TICKS[tickrate] + HITSTOP_BLOCK_TICKS[tickrate]
	var up := ends + GUARD_RAISE_TICKS[tickrate]
	var last := up + 1 + 2 * GUARD_RAISE_TICKS[tickrate]
	var duel := _duel(
		tickrate,
		_guarder(FIRST_TICK, last, PackedInt32Array([up]), FACING_THE_ATTACKER),
		PackedInt32Array([press]),
	)
	duel.run_through(last)
	var combat := duel.fighter(0).combat
	var restored := _target_at(duel, up - 1)
	assert_bool(Combat.guard_raised_from_rest(restored, combat)) \
			.override_failure_message(_line(up - 1, restored)).is_false()
	var dropped := _target_at(duel, up)
	assert_int(dropped.action).override_failure_message(_line(up, dropped)).is_equal(
		FighterState.Action.NONE
	)
	for tick: int in range(up + 1, last + 1):
		var state := _target_at(duel, tick)
		assert_int(state.action_since).override_failure_message(_line(tick, state)).is_equal(up + 1)
		assert_bool(Combat.guard_raised_from_rest(state, combat)) \
				.override_failure_message(_line(tick, state)).is_true()


# A light taken without the guard, the button held from the tick after the contact: no guard in
# the hitstun, and on its end the guard rises from rest, since it was down.
func test_after_a_hitstun_with_the_button_held_the_guard_rises_from_rest(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var press := FIRST_TICK + PRESS_AFTER_HOLD
	var contact := press + WINDUP_TICKS[tickrate]
	var ends := contact + HITSTUN_TICKS[tickrate] + HITSTOP_HIT_TICKS[tickrate]
	var last := ends + 2 * GUARD_RAISE_TICKS[tickrate]
	var duel := _duel(
		tickrate,
		_guarder(contact + 1, last, PackedInt32Array(), FACING_THE_ATTACKER),
		PackedInt32Array([press]),
	)
	duel.run_through(last)
	var combat := duel.fighter(0).combat
	var stunned := _target_at(duel, ends - 1)
	assert_int(stunned.action).override_failure_message(_line(ends - 1, stunned)).is_equal(
		FighterState.Action.HITSTUN
	)
	for tick: int in range(ends, last + 1):
		var state := _target_at(duel, tick)
		assert_int(state.action).override_failure_message(_line(tick, state)).is_equal(
			FighterState.Action.BLOCK
		)
		assert_int(state.action_since).override_failure_message(_line(tick, state)).is_equal(ends)
		assert_bool(Combat.guard_raised_from_rest(state, combat)) \
				.override_failure_message(_line(tick, state)).is_true()
