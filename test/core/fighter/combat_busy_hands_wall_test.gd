# Criterion 11 of TASK-12.5: the wall waits for the hands (glossario.md, "Regra das mãos";
# combate.md, "A matriz no tick": "A parede espera as mãos"; movimento.md, "Corrida na parede":
# "Como entra"; F-223 §2; DEC-0061), through the public interface of core/fighter, with MatrixRigs
# alone or under a Duel with a TickPhoto taken on every tick. With a move under way (its windup,
# its active or its recovery), in a stance (the parry's or the feint), in a stun (the hitstun, the
# blockstun or parried) or held in a grab, the body that touches a wall does not start the run; the
# run starts on the first tick the hands are free, if the body still touches the wall at the entry
# speed. With the hands free, the same touch starts the run at once.
# The body is put beside the wall by hand, in the air, moving along it, as the engine would have
# it (MovementRig.airborne), with the action the core's own rules gave it on the floor. "Touching"
# is the rig's own report, the wall facts of the tick (MoveFacts.wall_id), and "the hands are
# free" is the combat's own output of the tick, no action. Every number comes from docs/design,
# cited by section; ticks by hand from the ms, nearest tick with ties up.
extends GdUnitTestSuite

const MatrixRig := preload("res://test/core/fighter/matrix_rig.gd")
const GuardRig := preload("res://test/core/fighter/guard_rig.gd")
const Player := preload("res://test/core/fighter/grab_player.gd")
const MovementRig := preload("res://test/core/fighter/movement_rig.gd")
const Duel := preload("res://test/core/fighter/duel.gd")

const FIRST_TICK := 1000 # any tick: the rules read stamps, not counts (visao-geral.md)
# The moves' IDs (glossario.md).
const LIGHT := &"light_attack"
const AIR_LIGHT := &"air_light"
const CHARGED := &"charged_attack"
const GUARD_BREAK := MatrixRig.GUARD_BREAK
# The fighters of a Duel by name, the photo's key (DEC-0051 §1), and by index.
const DEFENDER_NAME := &"A"
const ATTACKER_NAME := &"B"
const DEFENDER := 0
const ATTACKER := 1

# combate.md, "Os golpes e as defesas": the light is 250 / 100 / 200 ms, 15 / 6 / 12 ticks, 33 in
# all; the charged 700 / 120 / 450 ms, 42 / 7 / 27, 76 in all ("livre desde F + 76"); the guard
# break 350 / 100 / 400 ms, 21 / 6 / 24, 51 in all ("livre desde F + 51").
const LIGHT_MS: Array[int] = [250, 100, 200]
const LIGHT_SWING_TICKS := 33
const CHARGED_MS: Array[int] = [700, 120, 450]
const CHARGED_SWING_TICKS := 76
const CHARGED_WINDUP_TICKS := 42
const BREAK_MS: Array[int] = [350, 100, 400]
const BREAK_SWING_TICKS := 51
# combate.md, "O parry no vazio": "a postura dura mais 27 ticks depois dela e acaba em P + 39":
# the window of 200 ms, 12 ticks, and the 450 ms, 27 ticks, of the parry that meets nothing.
const PARRY_WHIFF_MS: Array[int] = [200, 450]
const PARRY_WHIFF_TICKS := 39
# combate.md, "A finta": "recupera em 200 ms": FEINT for 12 ticks from the tick of the press.
const FEINT_MS := 200
const FEINT_TICKS := 12
# combate.md, "O tranco e a vantagem" and "O hitstop e o tremor": the light that lands stuns 24
# ticks and freezes 4; blocked, 15 and 2; whoever was parried is stunned 54 ticks and frozen 9
# alone, from the contact + 2 ("Quem foi aparado").
const LIGHT_HITSTUN_TICKS := 24
const LIGHT_HITSTOP_TICKS := 4
const LIGHT_BLOCKSTUN_TICKS := 15
const LIGHT_BLOCK_HITSTOP_TICKS := 2
const PARRIED_STUN_TICKS := 54
const PARRIED_HITSTOP_TICKS := 9
# combate.md, "O agarrão": "Os dois ficam presos, sem input, até C + 23".
const HELD_UNTIL := 23
# movimento.md, "Corrida na parede": "Velocidade mínima para entrar: 4 m/s, ao longo da parede";
# "Velocidade na parede: 8 m/s".
const WALL_ENTRY_SPEED_MPS := 4.0
const WALL_RUN_SPEED_MPS := 8.0
const BELOW_ENTRY_SPEED_MPS := 3.9

# The wall faces +X at x = 0. The body is put 2 cm in front of it, 10 m up, moving 8 m/s along
# it, down -Z: the rig reports the wall's contact from the next tick the movement runs, and the
# face's "along" grows toward -Z. Geometry of the rig, not design numbers.
const BESIDE_THE_WALL := Vector3(0.02, 10.0, 0.0)
const ALONG_THE_WALL := Vector3(0.0, 0.0, -8.0)
const WALL_A := &"ParedeA" # the id the adapter would report: the collider's path
const SHORT_FACE_ALONG_M := 2.0 # a face that ends before a light swung beside it does
# The attacker stands at the origin and swings down -Z: a defender 2,0 m dead ahead is touched by
# the light on its third active tick, 17 ticks after the press; one 1,5 m ahead by the charged on
# its first active tick, 42 after it; one 1,05 m ahead by the guard break's hand on its fourth
# slice, 24 after it (test/core/fighter/combat_block_test.gd, combat_parry_test.gd and
# combat_grab_test.gd).
const FACING := Vector3(0.0, 0.0, -2.0)
const LIGHT_CONTACT_OFFSET := 17
const CLOSE := Vector3(0.0, 0.0, -1.5)
const WITHIN_THE_HAND := Vector3(0.0, 0.0, -1.05)
const HAND_CONTACT_OFFSET := 24
const FACING_THE_ATTACKER := PI
const HIGH := Vector3(0.0, 10.0, 0.0)
const HAIR := 1e-6 # floating-point slack, not a design number
const SPARE_TICKS := 6 # ticks a run keeps going past the last event: arithmetic
const PRESS := FIRST_TICK + 12 # the tick the attacker of a Duel presses: arithmetic


func _fighter() -> MatrixRig:
	return MatrixRig.new(&"A", MovementRig.load_config(60), MatrixRig.load_combat(60), FIRST_TICK)


func _duel_rig(name: StringName, feet: Vector3, yaw: float) -> MatrixRig:
	return MatrixRig.new(
		name,
		MovementRig.load_config(60),
		MatrixRig.load_combat(60),
		FIRST_TICK,
		feet,
		yaw,
	)


# The camera's yaw that sends a move of the configuration the rig loaded along `direction`
# (combate.md, "A espada na mira"): the core turns the move by asin(side / convergence).
func _camera_for(direction: float, move: StringName) -> float:
	var side := MovementRig.load_config(60).aim_side
	var attack: AttackConfig = MatrixRig.load_combat(60).attacks[move]
	return MatrixRig.camera_for(direction, side, attack.aim_convergence)


func _assert_no(violations: Array[String]) -> void:
	assert_array(violations).override_failure_message(MatrixRig.brief(violations)).is_empty()


# One touch, by its command, with nothing else pressed.
func _press(command: StringName) -> TickInput:
	return MatrixRig.touching(MatrixRig.idle(), command)


# The body in the air beside the wall, by hand, at `velocity`: from the next tick its movement
# runs, the rig reports the wall's contact. Returns the wall.
func _put_beside_the_wall(body: MovementRig, velocity := ALONG_THE_WALL) -> MovementRig.FakeWall:
	body.floor_on = false
	var wall := body.add_wall(Vector3.RIGHT, 0.0, WALL_A)
	body.airborne(BESIDE_THE_WALL, velocity)
	return wall


# Whether the rig reported the wall's contact on the last tick the movement ran.
func _touches(one: GuardRig) -> bool:
	return one.rig.last_facts != null and one.rig.last_facts.wall_id == WALL_A


# Steps (step.call() runs one tick of the fighter) up to and including `free`. On every tick
# before it the hands are busy, the body touches the wall at the run's speed and stays in the
# air; on `free` the combat's output has no action, and the run starts on WALL_A on that very
# tick. A frozen tick moves nobody: only the mode is read on it.
func _wait_for_the_hands(one: GuardRig, step: Callable, free: int) -> Array[String]:
	var violations: Array[String] = []
	while one.tick() <= free:
		var tick := one.tick()
		step.call()
		var state := one.state()
		var action := MatrixRig.action_name(one.fought.action)
		if tick < free:
			if state.mode != FighterState.Mode.AIR:
				violations.append(
					"tick %d: in %s, the run started with %s"
					% [tick, MatrixRig.mode_name(state.mode), action]
				)
			if one.fought.action == FighterState.Action.NONE:
				violations.append("tick %d: the hands are free before %d" % [tick, free])
			if one.last_plan.frozen:
				continue
			if not _touches(one):
				violations.append("tick %d: the body does not touch the wall" % tick)
			if absf(one.velocity().z) < WALL_ENTRY_SPEED_MPS:
				violations.append("tick %d: too slow along the wall, %s" % [tick, one.velocity()])
		else:
			if one.fought.action != FighterState.Action.NONE:
				violations.append("tick %d: the hands are not free, %s" % [tick, action])
			if not _touches(one):
				violations.append("tick %d: the body does not touch the wall" % tick)
			var started := state.mode == FighterState.Mode.WALL_RUN and state.mode_since == free
			if not started or state.wall_id != WALL_A:
				violations.append(
					"tick %d: the run did not start, %s" % [tick, MatrixRig.matrix_line(state)]
				)
	return violations


# A fighter alone with a move or a stance the floor gave it on `first`, put beside the wall on
# the next tick, waits for `free`.
func _assert_the_run_waits_alone(fighter: MatrixRig, free: int) -> void:
	_put_beside_the_wall(fighter.rig)
	var idle := func() -> void:
		fighter.step(MatrixRig.idle())
	_assert_no(_wait_for_the_hands(fighter, idle, free))


# The conversion: the ms of the moves, of the stances and of the stuns are these ticks at 60.
func test_the_ms_of_the_busy_hands_are_these_ticks_at_60() -> void:
	var sums: Dictionary[int, Array] = {
		LIGHT_SWING_TICKS: LIGHT_MS,
		CHARGED_SWING_TICKS: CHARGED_MS,
		BREAK_SWING_TICKS: BREAK_MS,
		PARRY_WHIFF_TICKS: PARRY_WHIFF_MS,
	}
	for ticks: int in sums:
		var total := 0
		var phases: Array = sums[ticks]
		for ms: int in phases:
			total += Ticks.from_ms(ms, 60)
		assert_int(total).override_failure_message("%s ms are %d ticks" % [phases, total]) \
				.is_equal(ticks)
	assert_int(Ticks.from_ms(FEINT_MS, 60)).is_equal(FEINT_TICKS)


# The control: with the hands free, the body put beside the wall starts the run on the first tick
# its movement runs.
func test_with_the_hands_free_the_touch_starts_the_run_at_once() -> void:
	var fighter := _fighter()
	fighter.rest(3)
	_put_beside_the_wall(fighter.rig)
	var touch := fighter.tick()
	fighter.step(MatrixRig.idle())
	assert_bool(_touches(fighter)).override_failure_message("the rig reported no wall").is_true()
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.WALL_RUN)
	assert_int(fighter.state().mode_since).is_equal(touch)


# Criterion 11, a move under way: the light, the charged or the guard break fired on the floor
# and carried into the air beside a wall. Through the windup, the active and the recovery the
# body touches the wall and does not run; the run starts on the tick the move is over, F + 33,
# F + 76 or F + 51.
func test_with_a_move_under_way_the_run_waits_for_the_moves_end(
	move: StringName,
	swing_ticks: int,
	_test_parameters := [
		[LIGHT, LIGHT_SWING_TICKS],
		[CHARGED, CHARGED_SWING_TICKS],
		[GUARD_BREAK, BREAK_SWING_TICKS],
	],
) -> void:
	var fighter := _fighter()
	fighter.rest(3)
	var fire := fighter.tick()
	fighter.step(_press(move))
	assert_int(fighter.fought.action).override_failure_message("the move did not fire").is_equal(
		FighterState.Action.WINDUP
	)
	_assert_the_run_waits_alone(fighter, fire + swing_ticks)


# Criterion 11, the strike that descends: fired in the air, it keeps the hands on the sword for
# its 33 ticks, and the run on the wall the body flies beside starts on the tick it is over.
func test_with_the_strike_that_descends_under_way_the_run_waits_for_its_end() -> void:
	var fighter := _fighter()
	fighter.rig.floor_on = false
	fighter.rig.airborne(HIGH, Vector3.ZERO)
	MatrixRig.give_strike(fighter.state(), fighter.tick())
	var fire := fighter.tick()
	fighter.step(MatrixRig.press_light())
	var fired := MatrixRig.in_air_light(fighter.fought)
	assert_bool(fired).override_failure_message("the strike that descends did not fire").is_true()
	_assert_the_run_waits_alone(fighter, fire + LIGHT_SWING_TICKS)


# Criterion 11, a stance: the parry that meets nothing lasts to P + 38, and the run starts on
# P + 39.
func test_in_the_parry_stance_the_run_waits_for_the_stances_end() -> void:
	var fighter := _fighter()
	fighter.rest(3)
	var parry := fighter.tick()
	fighter.step(MatrixRig.press_parry())
	assert_int(fighter.fought.action).is_equal(FighterState.Action.PARRY)
	_assert_the_run_waits_alone(fighter, parry + PARRY_WHIFF_TICKS)


# Criterion 11, a stance: the feint lasts 12 ticks from the tick of the guard's press, and the
# run starts on the tick after them.
func test_in_the_feint_the_run_waits_for_the_feints_end() -> void:
	var fighter := _fighter()
	fighter.rest(3)
	fighter.step(MatrixRig.press_charged())
	fighter.rest(2)
	var feint := fighter.tick()
	fighter.step(MatrixRig.press_guard())
	assert_int(fighter.fought.action).is_equal(FighterState.Action.FEINT)
	_assert_the_run_waits_alone(fighter, feint + FEINT_TICKS)


# Failure: when the hands free, the run starts only if the body still touches the wall at the
# entry speed. A face that ended while the light was swinging, or a body that flies beside the
# wall at 3,9 m/s, below the 4 of the entry, starts no run when the light is over.
func test_when_the_hands_free_the_run_starts_only_if_the_body_still_touches_and_is_fast(
	the_face_ends: bool,
	_test_parameters := [[true], [false]],
) -> void:
	var fighter := _fighter()
	fighter.rest(3)
	var fire := fighter.tick()
	fighter.step(MatrixRig.press_light())
	var slow := Vector3(0.0, 0.0, -BELOW_ENTRY_SPEED_MPS)
	var wall := _put_beside_the_wall(fighter.rig, ALONG_THE_WALL if the_face_ends else slow)
	if the_face_ends:
		wall.along_max = SHORT_FACE_ALONG_M
	var violations: Array[String] = []
	var touched := false
	while fighter.tick() < fire + LIGHT_SWING_TICKS + SPARE_TICKS:
		var tick := fighter.tick()
		fighter.step(MatrixRig.idle())
		touched = touched or _touches(fighter)
		if fighter.state().mode != FighterState.Mode.AIR:
			violations.append("tick %d: in %s" % [tick, MatrixRig.mode_name(fighter.state().mode)])
	_assert_no(violations)
	assert_bool(touched).override_failure_message("the body never touched the wall").is_true()
	assert_bool(_touches(fighter)).override_failure_message("the face did not end") \
			.is_equal(not the_face_ends)
	assert_int(fighter.fought.action).is_equal(FighterState.Action.NONE)


# The defender at defender_feet, index 0, and the attacker at the origin, its `move` going down
# -Z, pressing it on PRESS, index 1; their scripts are added to `scripts`, in that order.
func _duel(defender_feet: Vector3, move: StringName, scripts: Array[Player]) -> Duel:
	var duel := Duel.new()
	var defender := Player.new(FACING_THE_ATTACKER)
	var attacker := Player.new(_camera_for(0.0, move))
	attacker.press(PRESS, move)
	scripts.append(defender)
	scripts.append(attacker)
	duel.add(_duel_rig(DEFENDER_NAME, defender_feet, FACING_THE_ATTACKER), defender.input)
	duel.add(_duel_rig(ATTACKER_NAME, Vector3.ZERO, 0.0), attacker.input)
	return duel


# Criterion 11, the hitstun: hit by a light on the floor at C, the body is put beside a wall. Out
# of the hitstop it flies beside it through the stun without running, and the run starts on the
# tick it acts again, C + 24 + 4.
func test_in_the_hitstun_the_run_waits_for_the_stuns_end() -> void:
	var scripts: Array[Player] = []
	var duel := _duel(FACING, LIGHT, scripts)
	var contact := PRESS + LIGHT_CONTACT_OFFSET
	duel.run_through(contact + 1)
	var victim := duel.fighter(DEFENDER)
	assert_int(victim.fought.action).override_failure_message(MatrixRig.line(victim.fought)) \
			.is_equal(FighterState.Action.HITSTUN)
	assert_int(victim.fought.hurt_tick).is_equal(contact)
	_put_beside_the_wall(victim.rig)
	var free := contact + LIGHT_HITSTUN_TICKS + LIGHT_HITSTOP_TICKS
	_assert_no(
		_wait_for_the_hands(
			victim,
			func() -> void:
				duel.step(),
			free,
		)
	)


# Criterion 11, the blockstun: the light is blocked on the floor at C, the guard is let go, and
# the body is put beside a wall. It flies beside it through the blockstun without running, and the
# run starts on the tick it acts again, C + 15 + 2.
func test_in_the_blockstun_the_run_waits_for_the_stuns_end() -> void:
	var scripts: Array[Player] = []
	var duel := _duel(FACING, LIGHT, scripts)
	var contact := PRESS + LIGHT_CONTACT_OFFSET
	scripts[DEFENDER].guard_from(FIRST_TICK, true)
	scripts[DEFENDER].guard_from(contact + 1, false)
	duel.run_through(contact + 1)
	var victim := duel.fighter(DEFENDER)
	assert_int(victim.fought.action).override_failure_message(MatrixRig.line(victim.fought)) \
			.is_equal(FighterState.Action.BLOCKSTUN)
	assert_int(victim.fought.block_tick).is_equal(contact)
	_put_beside_the_wall(victim.rig)
	var free := contact + LIGHT_BLOCKSTUN_TICKS + LIGHT_BLOCK_HITSTOP_TICKS
	_assert_no(
		_wait_for_the_hands(
			victim,
			func() -> void:
				duel.step(),
			free,
		)
	)


# Criterion 11, parried: the charged is parried at C, and whoever swung it is PARRIED from
# C + 2 and put beside a wall. It flies beside it through the stun without running, and the run
# starts on the tick it acts again, C + 54 + 9.
func test_parried_the_run_waits_for_the_stuns_end() -> void:
	var scripts: Array[Player] = []
	var duel := _duel(CLOSE, CHARGED, scripts)
	var contact := PRESS + CHARGED_WINDUP_TICKS
	scripts[DEFENDER].press(contact - 3, FighterCommand.PARRY)
	duel.run_through(contact + 2)
	var parried := duel.fighter(ATTACKER)
	assert_int(parried.fought.action).override_failure_message(MatrixRig.line(parried.fought)) \
			.is_equal(FighterState.Action.PARRIED)
	_put_beside_the_wall(parried.rig)
	var free := contact + PARRIED_STUN_TICKS + PARRIED_HITSTOP_TICKS
	_assert_no(
		_wait_for_the_hands(
			parried,
			func() -> void:
				duel.step(),
			free,
		)
	)


# Criterion 11, held in a grab: whoever was grabbed, GRABBED from C + 1, or whoever grabbed,
# GRABBING from C + 2, put beside a wall, starts no run while the hold lasts, up to C + 23.
func test_held_in_a_grab_the_body_starts_no_run(
	index: int,
	_test_parameters := [[DEFENDER], [ATTACKER]],
) -> void:
	var scripts: Array[Player] = []
	var duel := _duel(WITHIN_THE_HAND, GUARD_BREAK, scripts)
	var contact := PRESS + HAND_CONTACT_OFFSET
	duel.run_through(contact + 2)
	var held := duel.fighter(index)
	var is_held := MatrixRig.is_grabbed(held.fought) or MatrixRig.is_grabbing(held.fought)
	assert_bool(is_held).override_failure_message(MatrixRig.line(held.fought)).is_true()
	_put_beside_the_wall(held.rig)
	var violations: Array[String] = []
	var touched := false
	while duel.tick() <= contact + HELD_UNTIL:
		var tick := duel.tick()
		duel.step()
		touched = touched or _touches(held)
		var state := held.fought
		if not (MatrixRig.is_grabbed(state) or MatrixRig.is_grabbing(state)):
			violations.append("tick %d: no longer held, %s" % [tick, MatrixRig.line(state)])
		if held.state().mode == FighterState.Mode.WALL_RUN:
			violations.append("tick %d: the held body runs on the wall" % tick)
	_assert_no(violations)
	assert_bool(touched).override_failure_message("the held body never touched the wall").is_true()
