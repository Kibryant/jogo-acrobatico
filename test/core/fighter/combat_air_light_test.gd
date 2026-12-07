# Criteria 1, 2, 8 and 9 of TASK-12.5: the strike that descends and the strike per impulse
# (glossario.md, "Golpe que desce", "Golpe por pulo" and "Impulso"; combate.md, "A matriz de
# posição" and "A matriz no tick": "O golpe que desce", "No ar, só o leve", "Um golpe por pulo" and
# "O golpe da parede e o da soltura"; DEC-0053; DEC-0061), through the public interface of
# core/fighter, with the whole tick sandwich played by MatrixRig (Combat.step, then
# Movement.before_move, the engine by hand, Movement.after_move) and, for two fighters, a Duel
# with a TickPhoto taken on every tick.
# The light pressed in the AIR mode fires as `air_light`, with the light's times, cost, damage,
# stun and hitstop, its arc tilted 45° down, and landing in any phase does not cut it. The
# charged, the guard break, the parry and the guard do not come out in the air: the press waits in
# the one slot for the 150 ms. A flight has one strike per impulse (the body leaving the floor
# standing, the double jump, the wall jump and every release of the grapple), kept as two stamps:
# free while impulse_tick is newer than air_light_tick. The wall's strike is the wall jump
# followed by the light, and the release's the light after the release; neither comes out during
# the wall run or the pull.
# The new names are read by reflection (test/core/fighter/matrix_rig.gd). Every number comes from
# docs/design, cited by section; ticks by hand from the ms, nearest tick with ties up.
extends GdUnitTestSuite

const MatrixRig := preload("res://test/core/fighter/matrix_rig.gd")
const Player := preload("res://test/core/fighter/grab_player.gd")
const MovementRig := preload("res://test/core/fighter/movement_rig.gd")
const Duel := preload("res://test/core/fighter/duel.gd")

const FIRST_TICK := 1000 # any tick: the rules read stamps, not counts (visao-geral.md)
# The moves' IDs (glossario.md, "Golpe leve", "Golpe que desce", "Golpe carregado", "Quebra de
# guarda" and "Parry").
const LIGHT := &"light_attack"
const AIR_LIGHT := &"air_light"
const CHARGED := &"charged_attack"
const GUARD_BREAK := MatrixRig.GUARD_BREAK
const PARRY := &"parry"
# The fighters of a Duel by name, the photo's key (DEC-0051 §1), and by index.
const TARGET_NAME := &"A"
const ATTACKER_NAME := &"B"
const TARGET := 0
const ATTACKER := 1

# combate.md, "Os golpes e as defesas", the row "Golpe leve": 250 / 100 / 200 ms, 8 de stamina no
# início, 12 de dano; "A matriz no tick": "Tempos, custo, dano, tranco e paradinha são os do leve:
# 15, 6 e 12 ticks, 8 de stamina, 12 de dano, 24 de tranco e 4 de paradinha". By hand: 15 / 6 / 12
# ticks at 60 and 8 / 3 / 6 at 30, the 250 ms a tie of 7,5 that rounds up (DEC-0022).
const WINDUP_MS := 250
const ACTIVE_MS := 100
const RECOVERY_MS := 200
const WINDUP_TICKS: Dictionary[int, int] = { 30: 8, 60: 15 }
const ACTIVE_TICKS: Dictionary[int, int] = { 30: 3, 60: 6 }
const RECOVERY_TICKS: Dictionary[int, int] = { 30: 6, 60: 12 }
const LIGHT_COST := 8.0
const LIGHT_DAMAGE := 12
const HITSTUN_MS := 400
const HITSTUN_TICKS := 24
const HITSTOP_MS := 67
const HITSTOP_TICKS := 4
const STAMINA_MAX := 100.0 # movimento.md, "Stamina": "Máximo"
const MAX_HEALTH := 100 # partida.md, "A vida sem partida"
# movimento.md, "Perdão": "Buffer de input: 150 ms": 4,5 -> 5 ticks at 30 (tie up) and 9 at 60,
# inclusive: a press made on P still fires on P + 9 and is gone on P + 10 (DEC-0039; combate.md,
# "Na parede e na puxada, nada").
const BUFFER_MS := 150
const BUFFER_TICKS: Dictionary[int, int] = { 30: 5, 60: 9 }
# movimento.md, "Pulo e ar": "Custo do pulo duplo: 10"; "Controle no ar: 0,194 m/s por tick a 60".
const DOUBLE_JUMP_COST := 10.0
const AIR_ACCEL_PER_TICK_AT_60 := 0.194
# movimento.md, "Perdão": "Coyote time: 100 ms", 6 ticks at 60.
const COYOTE_TICKS := 6
# combate.md, "Os golpes e as defesas": the charged needs 25, the guard break and the parry cost
# 15.
const CHARGED_NEEDS := 25.0

# combate.md, "A matriz no tick": "O exemplo": "os pés de quem bate a 1,5 m do chão [...] Um alvo
# à frente a 1,4 m é tocado no 3º tick ativo, F + 17 [...] Ele aplica o contato em F + 18, congela
# até F + 21 e volta a agir em F + 45. Quem bateu congela no ar de F + 19 a F + 22, sem cair, e
# fica livre em F + 37."
const FEET_UP_M := 1.5
const AHEAD_M := 1.4
const THIRD_SLICE := 3
const CONTACT_OFFSET := 17
const TARGET_FREE_OFFSET := 45
const ATTACKER_FREE_OFFSET := 37
# "Pousar não corta": "pousado, o golpe inclinado pega dos corpos encostados (0,70 m) a 1,55 m,
# contra os 0,70 a 2,43 m do leve plano": on the same floor a target 2,0 m ahead is beyond the
# tilted arc and within the flat one, which touches it on its third active tick (combat_contact_
# test.gd: the tip at theta 0), and a target 1,0 m ahead is within both.
const BEYOND_THE_TILTED_ARC_M := 2.0
const WITHIN_THE_TILTED_ARC_M := 1.0

# The geometry of the rigs, not design numbers. The wall run's approach of
# test/core/fighter/movement_wall_test.gd: 0,9 m from the face, 10 m up, 2 m/s into it, falling at
# 6 m/s, 8 m/s along it (movimento.md, "Corrida na parede": "Velocidade na parede").
const WALL_APPROACH := Vector3(0.9, 10.0, 0.0)
const WALL_VELOCITY := Vector3(-2.0, -6.0, -8.0)
const WALL_A := &"ParedeA" # the id the adapter would report: the collider's path
const WALL_END_ALONG_M := 8.0 # where a face ends, in the run's direction, ahead of the touch
# A grapple point up and ahead, some 9 m from the point O: within the 3 to 25 m of the reach
# (movimento.md, "Gancho"), and the pull of 18 m/s lasts about half a second.
const POINT_UP_AHEAD := Vector3(0.0, 6.0, -8.0)
# The stopping wall of test/core/fighter/movement_grapple_test.gd: 3 m ahead of a pull that goes
# 12 m straight ahead, 10 m up.
const BLOCKER_Z := -3.0
const BLOCKER := &"Bloqueio"
const PULL_AHEAD_M := 12.0
const HIGH := Vector3(0.0, 10.0, 0.0)
# Another fighter's head: its top 1,8 m up (movimento.md, "O corpo": "Altura da cápsula"); the
# feet come down on it 0,2 m off its axis.
const HEAD_TOP_M := 1.8
const ONTO_THE_HEAD := Vector3(0.2, 2.8, 0.0)
const FAR := Vector3(50.0, 0.0, 0.0) # a fighter whose body is elsewhere
const FORWARD := Vector2(0, 1) # move.y goes forward: yaw 0 looks down -Z (TASK-9 plan)
const HAIR := 1e-6 # floating-point slack, not a design number
const PLACE_HAIR := 1e-4 # positions are single-precision vectors
const YAW_STEP := 0.05 # rad per tick the camera turns: arithmetic
const FIRST_YAW := 0.3 # rad, arithmetic
const SOME_PITCH := -0.7 # rad: the camera looking down, as at a target below; arithmetic
const SPARE_TICKS := 6 # ticks a run keeps going past the last event: arithmetic


func _fighter(tickrate: int, feet := Vector3.ZERO, name := ATTACKER_NAME) -> MatrixRig:
	return MatrixRig.new(
		name,
		MovementRig.load_config(tickrate),
		MatrixRig.load_combat(tickrate),
		FIRST_TICK,
		feet,
	)


func _swing_ticks(tickrate: int) -> int:
	return WINDUP_TICKS[tickrate] + ACTIVE_TICKS[tickrate] + RECOVERY_TICKS[tickrate]


func _phase_of(state: FighterState) -> String:
	if state.action == FighterState.Action.NONE:
		return "NONE"
	return (
		"%s since %d with %s"
		% [MatrixRig.action_name(state.action), state.action_since, state.action_move]
	)


# The phase a swing of `move` fired at `first` is in at `tick`, with no hitstop, as a line.
func _expected_phase(first: int, tick: int, tickrate: int, move: StringName) -> String:
	var active_from := first + WINDUP_TICKS[tickrate]
	var recovery_from := active_from + ACTIVE_TICKS[tickrate]
	var end := recovery_from + RECOVERY_TICKS[tickrate]
	if tick < first or tick >= end:
		return "NONE"
	if tick < active_from:
		return "WINDUP since %d with %s" % [first, move]
	if tick < recovery_from:
		return "ACTIVE since %d with %s" % [active_from, move]
	return "RECOVERY since %d with %s" % [recovery_from, move]


func _assert_no(violations: Array[String]) -> void:
	assert_array(violations).override_failure_message(MatrixRig.brief(violations)).is_empty()


# The combat's output of a tick is the first tick of the windup of `move`.
func _assert_fired(state: FighterState, tick: int, move: StringName) -> void:
	var message := "tick %d: %s, expected WINDUP since %d with %s" % [
		tick,
		MatrixRig.matrix_line(state),
		tick,
		move,
	]
	assert_int(state.action).override_failure_message(message).is_equal(FighterState.Action.WINDUP)
	assert_int(state.action_since).override_failure_message(message).is_equal(tick)
	assert_str(String(state.action_move)).override_failure_message(message).is_equal(String(move))


func _assert_none(state: FighterState) -> void:
	var message := "%s, expected no action" % MatrixRig.matrix_line(state)
	assert_int(state.action).override_failure_message(message).is_equal(FighterState.Action.NONE)


func _assert_slot(state: FighterState, command: StringName, buffered_tick: int) -> void:
	var slot := "slot holds (%s, %d), expected (%s, %d)" % [
		state.buffered_command,
		state.buffered_tick,
		command,
		buffered_tick,
	]
	assert_str(String(state.buffered_command)).override_failure_message(slot).is_equal(
		String(command)
	)
	assert_int(state.buffered_tick).override_failure_message(slot).is_equal(buffered_tick)


func _assert_empty_slot(state: FighterState) -> void:
	_assert_slot(state, FighterCommand.NONE, FighterState.NEVER)


func _assert_stamp(actual: int, expected: int, what: String) -> void:
	var message := "%s is %d, expected %d" % [what, actual, expected]
	assert_int(actual).override_failure_message(message).is_equal(expected)


# One touch, by its command, with nothing else pressed.
func _press(command: StringName, yaw := 0.0) -> TickInput:
	return MatrixRig.touching(MatrixRig.idle(yaw), command)


# The fighter is in the air with a strike: the light pressed now fires on this very tick as the
# strike that descends, pays its 8 on it and stamps air_light_tick. Returns the fire tick.
func _assert_the_light_fires_as_the_strike(fighter: MatrixRig) -> int:
	var press := fighter.tick()
	var mode := "tick %d starts in %s, expected AIR" % [
		press,
		MatrixRig.mode_name(fighter.state().mode),
	]
	assert_int(fighter.state().mode).override_failure_message(mode).is_equal(FighterState.Mode.AIR)
	fighter.step(MatrixRig.press_light())
	_assert_fired(fighter.fought, press, AIR_LIGHT)
	_assert_empty_slot(fighter.fought)
	_assert_stamp(fighter.fought.stamina_spent_tick, press, "stamina_spent_tick")
	_assert_stamp(MatrixRig.air_light_tick(fighter.fought), press, "air_light_tick")
	return press


# The fighter is in the air without a strike: the light pressed now does not come out, nothing is
# paid, and the press waits in the slot for the whole window and is gone on the tick after it.
func _assert_the_light_waits_and_is_dropped(fighter: MatrixRig) -> void:
	var tickrate := fighter.config().tickrate
	var press := fighter.tick()
	var paid_before := fighter.state().stamina_spent_tick
	var struck_before := MatrixRig.air_light_tick(fighter.state())
	var violations: Array[String] = []
	for offset: int in BUFFER_TICKS[tickrate] + 1:
		fighter.step(MatrixRig.press_light() if offset == 0 else MatrixRig.idle())
		var state := fighter.fought
		if state.action != FighterState.Action.NONE:
			violations.append("tick %d: %s" % [press + offset, _phase_of(state)])
		if state.buffered_command != FighterCommand.LIGHT_ATTACK or state.buffered_tick != press:
			violations.append(
				"tick %d: slot (%s, %d)"
				% [press + offset, state.buffered_command, state.buffered_tick]
			)
	fighter.step(MatrixRig.idle())
	_assert_no(violations)
	_assert_none(fighter.fought)
	_assert_empty_slot(fighter.fought)
	_assert_stamp(fighter.fought.stamina_spent_tick, paid_before, "stamina_spent_tick")
	_assert_stamp(MatrixRig.air_light_tick(fighter.fought), struck_before, "air_light_tick")


# Idles until the fighter lands; returns the landing tick, the one whose after_move saw the floor
# (the rig's own predicate: state().on_floor).
func _idle_until_landed(fighter: MatrixRig) -> int:
	for _step: int in range(1, 5 * fighter.config().tickrate + 1):
		fighter.step(MatrixRig.idle())
		if fighter.state().on_floor:
			return fighter.tick() - 1
	fail("never landed at %d ticks" % fighter.config().tickrate)
	return 0


# How many ticks after its press a plain jump lands: the landing tick is the one whose after_move
# saw the floor.
func _jump_ticks(tickrate: int) -> int:
	var fighter := _fighter(tickrate)
	var jump := fighter.tick()
	fighter.step(MovementRig.press_jump())
	return _idle_until_landed(fighter) - jump


# Jumps now from the floor and takes the floor away, as over a pit: the flight never ends.
# Returns the jump's tick.
func _jump_over_a_pit(fighter: MatrixRig) -> int:
	var jump := fighter.tick()
	fighter.step(MovementRig.press_jump())
	fighter.rig.floor_on = false
	assert_int(fighter.state().mode).override_failure_message("the jump did not leave the floor") \
			.is_equal(FighterState.Mode.AIR)
	return jump


# The body in the air by hand, far above a floor that is not there, with no impulse and no strike:
# both stamps as a fresh state has them (MovementRig.airborne leaves them).
func _in_the_air_by_hand(fighter: MatrixRig) -> void:
	fighter.rig.floor_on = false
	fighter.rig.airborne(HIGH, Vector3.ZERO)


# The wall at x = 0 facing +X; the body approaches it in the air and runs along -Z. Returns the
# entry tick, the first whose state is the wall run.
func _run_on_wall_a(fighter: MatrixRig, with_wall := true) -> int:
	var body := fighter.rig
	body.floor_on = false
	if with_wall:
		body.add_wall(Vector3.RIGHT, 0.0, WALL_A)
	body.airborne(WALL_APPROACH, WALL_VELOCITY)
	for _step: int in 2 * fighter.config().tickrate:
		fighter.step(MatrixRig.idle())
		if fighter.state().mode == FighterState.Mode.WALL_RUN:
			return fighter.tick() - 1
	fail("never started a wall run")
	return -1


# Presses the grapple now from rest on the floor, the ray finding the point up and ahead; the hook
# bites on this tick. Returns the fire tick.
func _fire_the_grapple(fighter: MatrixRig, point: Vector3) -> int:
	fighter.rig.aim_hit = true
	fighter.rig.aim_point = point
	var fire := fighter.tick()
	fighter.step(MovementRig.press_grapple())
	var fired := fighter.state().grapple_fired_tick
	assert_int(fired).override_failure_message("the hook did not bite").is_equal(fire)
	return fire


# Idles until the grapple's end is stamped; returns the release tick, or fails.
func _until_released(fighter: MatrixRig, limit: int) -> int:
	var end_before := fighter.state().grapple_end_tick
	for _step: int in limit:
		fighter.step(MatrixRig.idle())
		if fighter.state().grapple_end_tick != end_before:
			return fighter.tick() - 1
	fail("no release within %d ticks" % limit)
	return -1


# Idles until the state is in the pull; returns the first tick whose state is GRAPPLE, or fails.
func _until_pulled(fighter: MatrixRig, limit: int) -> int:
	for _step: int in limit:
		fighter.step(MatrixRig.idle())
		if fighter.state().mode == FighterState.Mode.GRAPPLE:
			return fighter.tick() - 1
	fail("the pull never started within %d ticks" % limit)
	return -1


func _duel_rig(name: StringName, feet: Vector3, yaw := 0.0) -> MatrixRig:
	return MatrixRig.new(
		name,
		MovementRig.load_config(60),
		MatrixRig.load_combat(60),
		FIRST_TICK,
		feet,
		yaw,
	)


# Where the swing of a fighter whose camera looks along `yaw` goes (combate.md, "A espada na
# mira"): the core's own function, with the side of the configuration the rig loaded.
func _swing_yaw(yaw: float) -> float:
	var config := MovementRig.load_config(60)
	var light: AttackConfig = MatrixRig.load_combat(60).attacks[LIGHT]
	return Aim.swing_yaw(yaw, config.aim_side, light.aim_convergence)

# --- The conversions ---


# The ms of the strike that descends are the light's, and these ticks: 250, 100 and 200 ms are 15,
# 6 and 12 ticks at 60 and 8 (the tie of 7,5, up), 3 and 6 at 30; the 400 ms of the hitstun are 24
# and the 67 ms of the hitstop 4; the 150 ms of the buffer are 9 at 60 and 5 (the tie of 4,5, up)
# at 30.
func test_the_ms_of_the_strike_that_descends_are_these_ticks(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	assert_int(Ticks.from_ms(WINDUP_MS, tickrate)).is_equal(WINDUP_TICKS[tickrate])
	assert_int(Ticks.from_ms(ACTIVE_MS, tickrate)).is_equal(ACTIVE_TICKS[tickrate])
	assert_int(Ticks.from_ms(RECOVERY_MS, tickrate)).is_equal(RECOVERY_TICKS[tickrate])
	assert_int(Ticks.from_ms(BUFFER_MS, tickrate)).is_equal(BUFFER_TICKS[tickrate])
	assert_int(Ticks.from_ms(HITSTUN_MS, 60)).is_equal(HITSTUN_TICKS)
	assert_int(Ticks.from_ms(HITSTOP_MS, 60)).is_equal(HITSTOP_TICKS)
	assert_int(CONTACT_OFFSET).is_equal(WINDUP_TICKS[60] + THIRD_SLICE - 1)
	assert_int(TARGET_FREE_OFFSET).is_equal(CONTACT_OFFSET + HITSTUN_TICKS + HITSTOP_TICKS)
	assert_int(ATTACKER_FREE_OFFSET).is_equal(_swing_ticks(60) + HITSTOP_TICKS)

# --- Criterion 1: the light in the air is the strike that descends ---


# The names: the command no key presses, and "in the air" as the combat reads it: the air, the
# wall run and the pull; the floor and the dash are not (glossario.md, "No ar").
func test_the_names_of_the_matrix_exist() -> void:
	assert_str(String(MatrixRig.air_light_command())).is_equal(String(AIR_LIGHT))
	assert_bool(MatrixRig.has_stamps()) \
			.override_failure_message("FighterState has no impulse_tick and air_light_tick") \
			.is_true()
	assert_int(MatrixRig.is_airborne(FighterState.Mode.AIR)).is_equal(MatrixRig.YES)
	assert_int(MatrixRig.is_airborne(FighterState.Mode.WALL_RUN)).is_equal(MatrixRig.YES)
	assert_int(MatrixRig.is_airborne(FighterState.Mode.GRAPPLE)).is_equal(MatrixRig.YES)
	assert_int(MatrixRig.is_airborne(FighterState.Mode.GROUND)).is_equal(MatrixRig.NO)
	assert_int(MatrixRig.is_airborne(FighterState.Mode.DASH)).is_equal(MatrixRig.NO)


# None: a fresh state never had an impulse nor a strike, so it has no strike to give, and the copy
# carries both stamps (the rollback restores what copy() copies).
func test_a_fresh_state_has_no_impulse_and_no_strike_and_the_copy_carries_both() -> void:
	var state := FighterState.new()
	assert_int(MatrixRig.impulse_tick(state)).is_equal(FighterState.NEVER)
	assert_int(MatrixRig.air_light_tick(state)).is_equal(FighterState.NEVER)
	assert_bool(MatrixRig.strike_free(state)).is_false()
	state.set(MatrixRig.IMPULSE_TICK, 1234)
	state.set(MatrixRig.AIR_LIGHT_TICK, 1200)
	var copy := state.copy()
	assert_int(MatrixRig.impulse_tick(copy)).is_equal(1234)
	assert_int(MatrixRig.air_light_tick(copy)).is_equal(1200)
	copy.set(MatrixRig.IMPULSE_TICK, FighterState.NEVER)
	assert_int(MatrixRig.impulse_tick(state)).is_equal(1234)


# Criterion 1: after a jump from the floor at T, the light pressed on T + 1 fires on T + 1 as the
# strike that descends: the windup of `air_light`, 8 of stamina paid on that tick, the strike's
# stamp, the slot empty; the jump stamped the impulse on T.
func test_the_light_pressed_in_the_air_fires_as_the_strike_that_descends_and_pays_8(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var fighter := _fighter(tickrate)
	var jump := fighter.tick()
	fighter.step(MovementRig.press_jump())
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), jump, "impulse_tick")
	var fire := _assert_the_light_fires_as_the_strike(fighter)
	assert_int(fire).is_equal(jump + 1)
	assert_float(fighter.stamina()).override_failure_message("the bar is %s" % fighter.stamina()) \
			.is_equal_approx(STAMINA_MAX - LIGHT_COST, HAIR)
	assert_int(fighter.state().mode).override_failure_message("the strike changed the mode") \
			.is_equal(FighterState.Mode.AIR)


# Criterion 1: the strike that descends runs the light's phases, 15, 6 and 12 ticks at 60 and 8, 3
# and 6 at 30, one after the other, and is over on F + 33 or F + 17; no input cuts it.
func test_the_strike_that_descends_runs_the_lights_phases_and_no_input_cuts_it(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var fighter := _fighter(tickrate)
	_jump_over_a_pit(fighter)
	var fire := fighter.tick()
	var violations: Array[String] = []
	var inputs: Dictionary[int, TickInput] = {
		0: MatrixRig.press_light(),
		2: MovementRig.press_jump(),
		4: MovementRig.press_dash(),
		6: MatrixRig.press_light(),
		WINDUP_TICKS[tickrate]: MovementRig.press_jump(),
	}
	for offset: int in _swing_ticks(tickrate):
		var input: TickInput = inputs.get(offset, MatrixRig.walk(FORWARD))
		fighter.step(input)
		var seen := _phase_of(fighter.fought)
		var expected := _expected_phase(fire, fire + offset, tickrate, AIR_LIGHT)
		if seen != expected:
			violations.append("tick F + %d: %s, expected %s" % [offset, seen, expected])
		if fighter.state().mode != FighterState.Mode.AIR:
			violations.append("tick F + %d: left the air" % offset)
	_assert_no(violations)
	assert_float(fighter.stamina()).override_failure_message("a command came out of the swing") \
			.is_greater_equal(STAMINA_MAX - LIGHT_COST - HAIR)


# Criterion 1: landing does not cut the strike that descends. Pressed on the landing tick itself,
# the last tick that starts in the air, or 5, 17 or 25 ticks before it, it lands in its windup,
# in its active or in its recovery, and the phases run on as in the air, still as `air_light`.
func test_landing_in_any_phase_does_not_cut_the_strike_that_descends(
	ticks_before_the_landing: int,
	landing_phase: FighterState.Action,
	_test_parameters := [
		[0, FighterState.Action.WINDUP],
		[5, FighterState.Action.WINDUP],
		[17, FighterState.Action.ACTIVE],
		[25, FighterState.Action.RECOVERY],
	],
) -> void:
	var fighter := _fighter(60)
	var jump := fighter.tick()
	var landing := jump + _jump_ticks(60)
	var fire := landing - ticks_before_the_landing
	assert_int(fire).is_greater(jump)
	fighter.step(MovementRig.press_jump())
	while fighter.tick() < fire:
		fighter.step(MatrixRig.idle())
	var violations: Array[String] = []
	var landed_in := FighterState.Action.NONE
	for offset: int in _swing_ticks(60) + 2:
		var tick := fighter.tick()
		fighter.step(MatrixRig.press_light() if offset == 0 else MatrixRig.idle())
		var seen := _phase_of(fighter.fought)
		var expected := _expected_phase(fire, tick, 60, AIR_LIGHT)
		if seen != expected:
			violations.append("tick F + %d: %s, expected %s" % [offset, seen, expected])
		if tick == landing:
			landed_in = fighter.fought.action
			if not fighter.state().on_floor:
				violations.append("tick %d: not landed" % tick)
	_assert_no(violations)
	assert_int(landed_in) \
			.override_failure_message("landed in %s" % MatrixRig.action_name(landed_in)) \
			.is_equal(landing_phase)
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.GROUND)


# Criterion 1, "a forma é a do disparo": the strike that descends pressed on the last tick in the
# air lands in its windup and stays tilted on the floor: a target 2,0 m dead ahead, which the
# flat light touches, is beyond it, and one 1,0 m ahead is touched for 12.
func test_the_strike_that_lands_in_its_windup_stays_tilted_on_the_floor(
	target_ahead: float,
	touched: bool,
	_test_parameters := [[BEYOND_THE_TILTED_ARC_M, false], [WITHIN_THE_TILTED_ARC_M, true]],
) -> void:
	var jump := FIRST_TICK + 5
	var fire := jump + _jump_ticks(60)
	var along := Basis(Vector3.UP, _swing_yaw(0.0)) * Vector3.FORWARD
	var target := Player.new(PI)
	var attacker := Player.new(0.0)
	attacker.press(jump, FighterCommand.JUMP)
	attacker.press(fire, FighterCommand.LIGHT_ATTACK)
	var duel := Duel.new()
	duel.add(_duel_rig(TARGET_NAME, along * target_ahead, PI), target.input)
	duel.add(_duel_rig(ATTACKER_NAME, Vector3.ZERO), attacker.input)
	duel.run_through(fire + _swing_ticks(60) + HITSTOP_TICKS + SPARE_TICKS)
	_assert_fired(duel.row_at(fire).fought[ATTACKER], fire, AIR_LIGHT)
	assert_int(duel.row_at(fire).ends[ATTACKER].mode).override_failure_message("did not land") \
			.is_equal(FighterState.Mode.GROUND)
	var contact := duel.contact_tick_of(ATTACKER)
	var last := duel.rows[duel.rows.size() - 1].ends[TARGET]
	if touched:
		assert_int(contact).override_failure_message("the tilted arc missed %s m away"
		% target_ahead) \
				.is_between(fire + WINDUP_TICKS[60], fire + WINDUP_TICKS[60] + ACTIVE_TICKS[60] - 1)
		assert_int(last.health).is_equal(MAX_HEALTH - LIGHT_DAMAGE)
		assert_str(String(duel.row_at(contact).fought[ATTACKER].contact_move)).is_equal(
			String(AIR_LIGHT)
		)
	else:
		assert_int(contact) \
				.override_failure_message("a flat arc: contact at %d, 2,0 m ahead" % contact) \
				.is_equal(FighterState.NEVER)
		assert_int(last.health).is_equal(MAX_HEALTH)


# The control of the test above: the light pressed standing is flat, and touches the target 2,0 m
# dead ahead on its third active tick.
func test_the_light_pressed_standing_stays_flat_and_reaches_2_m() -> void:
	var fire := FIRST_TICK + 5
	var along := Basis(Vector3.UP, _swing_yaw(0.0)) * Vector3.FORWARD
	var target := Player.new(PI)
	var attacker := Player.new(0.0)
	attacker.press(fire, FighterCommand.LIGHT_ATTACK)
	var duel := Duel.new()
	duel.add(_duel_rig(TARGET_NAME, along * BEYOND_THE_TILTED_ARC_M, PI), target.input)
	duel.add(_duel_rig(ATTACKER_NAME, Vector3.ZERO), attacker.input)
	duel.run_through(fire + _swing_ticks(60) + HITSTOP_TICKS + SPARE_TICKS)
	_assert_fired(duel.row_at(fire).fought[ATTACKER], fire, LIGHT)
	assert_int(duel.contact_tick_of(ATTACKER)).is_equal(fire + CONTACT_OFFSET)
	assert_str(String(duel.row_at(fire + CONTACT_OFFSET).fought[ATTACKER].contact_move)).is_equal(
		String(LIGHT)
	)


# Criterion 1, the example: the attacker's feet 1,5 m above the target's, the target 1,4 m ahead
# along the swing. The photos of the first three active ticks show it there (DEC-0051 §1): the
# first two slices pass beside it and the third touches, F + 17. The target takes the 12 on
# F + 18, is frozen up to F + 21 and acts again on F + 45; the attacker is frozen in the air from
# F + 19 to F + 22, without falling, and is free on F + 37.
func test_from_1_5_m_up_a_target_1_4_m_ahead_is_touched_on_the_third_active_tick() -> void:
	var jump := FIRST_TICK + 5
	var fire := jump + 1
	var contact := fire + CONTACT_OFFSET
	var target := Player.new(PI)
	var attacker := Player.new(0.0)
	attacker.press(jump, FighterCommand.JUMP)
	attacker.press(fire, FighterCommand.LIGHT_ATTACK)
	var duel := Duel.new()
	duel.add(_duel_rig(TARGET_NAME, FAR, PI), target.input)
	duel.add(_duel_rig(ATTACKER_NAME, Vector3.ZERO), attacker.input)
	var seen_at := Vector3(0.0, -FEET_UP_M, -AHEAD_M)
	for slice: int in range(1, THIRD_SLICE + 1):
		var tick := fire + WINDUP_TICKS[60] + slice - 1
		var row := MatrixRig.run_staged(duel, tick, TARGET, ATTACKER, seen_at, _swing_yaw(0.0))
		var stamped := row.fought[ATTACKER].contact_tick
		if slice < THIRD_SLICE:
			assert_int(stamped).override_failure_message("slice %d touched" % slice).is_equal(
				FighterState.NEVER
			)
	var last := fire + TARGET_FREE_OFFSET + SPARE_TICKS
	duel.run_through(last)
	_assert_fired(duel.row_at(fire).fought[ATTACKER], fire, AIR_LIGHT)
	var stamp := duel.row_at(contact).fought[ATTACKER]
	var touch := "tick %d: contact (%d, %s, %s)" % [
		contact,
		stamp.contact_tick,
		stamp.contact_target,
		stamp.contact_move,
	]
	assert_int(stamp.contact_tick).override_failure_message(touch).is_equal(contact)
	assert_str(String(stamp.contact_target)).override_failure_message(touch).is_equal(
		String(TARGET_NAME)
	)
	assert_str(String(stamp.contact_move)).override_failure_message(touch).is_equal(
		String(AIR_LIGHT)
	)
	# The target: the light's damage, stun and hitstop, from the contact.
	var hit := duel.row_at(contact + 1).fought[TARGET]
	assert_int(hit.action).override_failure_message(MatrixRig.line(hit)).is_equal(
		FighterState.Action.HITSTUN
	)
	assert_int(hit.hurt_tick).is_equal(contact)
	assert_int(hit.health).is_equal(MAX_HEALTH - LIGHT_DAMAGE)
	_assert_no(
		MatrixRig.frozen_violations(duel, TARGET, contact + 1, contact + HITSTOP_TICKS, last)
	)
	var still_stunned := duel.row_at(fire + TARGET_FREE_OFFSET - 1).fought[TARGET]
	assert_int(still_stunned.action).is_equal(FighterState.Action.HITSTUN)
	_assert_none(duel.row_at(fire + TARGET_FREE_OFFSET).fought[TARGET])
	# The attacker: frozen where it is, in the air, and free 4 ticks later than without the hit.
	_assert_no(
		MatrixRig.frozen_violations(duel, ATTACKER, contact + 2, contact + 1 + HITSTOP_TICKS, last),
	)
	var before := duel.row_at(contact + 1)
	var frozen := duel.row_at(contact + 1 + HITSTOP_TICKS)
	assert_int(frozen.ends[ATTACKER].mode).is_equal(FighterState.Mode.AIR)
	assert_float(frozen.feet[ATTACKER].y).override_failure_message("not in the air").is_greater(0.0)
	assert_vector(frozen.feet[ATTACKER]).override_failure_message("fell while frozen") \
			.is_equal_approx(before.feet[ATTACKER], Vector3.ONE * PLACE_HAIR)
	var last_recovery := duel.row_at(fire + ATTACKER_FREE_OFFSET - 1).fought[ATTACKER]
	assert_int(last_recovery.action).override_failure_message(_phase_of(last_recovery)).is_equal(
		FighterState.Action.RECOVERY
	)
	assert_str(String(last_recovery.action_move)).is_equal(String(AIR_LIGHT))
	_assert_none(duel.row_at(fire + ATTACKER_FREE_OFFSET).fought[ATTACKER])


# Criterion 1, the ledge: the floor ends under the body on X, and the light pressed on X + 1, the
# first tick that starts in the air, is the strike that descends.
func test_the_light_on_the_first_air_tick_after_a_ledge_is_the_strike_that_descends() -> void:
	var fighter := _fighter(60)
	fighter.rest(3)
	fighter.rig.floor_on = false
	var ledge := fighter.tick()
	fighter.step(MatrixRig.idle())
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), ledge, "impulse_tick")
	var fire := _assert_the_light_fires_as_the_strike(fighter)
	assert_int(fire).is_equal(ledge + 1)


# Limit: the light pressed on the very tick the floor ends still starts standing, so it is the
# ground's light, flat; it runs on in the air, spends no strike, and the flight keeps the one the
# ledge gave it for after.
func test_the_light_pressed_on_the_tick_the_floor_ends_is_the_grounds_light() -> void:
	var fighter := _fighter(60)
	fighter.rest(3)
	fighter.rig.floor_on = false
	var ledge := fighter.tick()
	fighter.step(MatrixRig.press_light())
	_assert_fired(fighter.fought, ledge, LIGHT)
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	var violations: Array[String] = []
	for offset: int in range(1, _swing_ticks(60)):
		fighter.step(MatrixRig.idle())
		var seen := _phase_of(fighter.fought)
		var expected := _expected_phase(ledge, ledge + offset, 60, LIGHT)
		if seen != expected:
			violations.append("tick F + %d: %s, expected %s" % [offset, seen, expected])
	_assert_no(violations)
	_assert_stamp(MatrixRig.air_light_tick(fighter.state()), FighterState.NEVER, "air_light_tick")
	_assert_the_light_fires_as_the_strike(fighter)


# Criterion 1, the direction: during the windup the strike's direction follows the camera, by its
# yaw alone, whatever the pitch (DEC-0057 §2), through the convergence; from the first active tick
# to the end it stays as the last tick of the windup left it, however the camera turns.
func test_the_strike_follows_the_camera_in_its_windup_by_the_yaw_alone_and_is_fixed_after() -> void:
	var fighter := _fighter(60)
	_jump_over_a_pit(fighter)
	var windup := WINDUP_TICKS[60]
	var light: AttackConfig = fighter.combat.attacks[LIGHT]
	var side := fighter.config().aim_side
	var fixed := Aim.swing_yaw(FIRST_YAW + YAW_STEP * (windup - 1), side, light.aim_convergence)
	var violations: Array[String] = []
	for offset: int in _swing_ticks(60):
		var yaw := FIRST_YAW + YAW_STEP * offset
		var input := (
			MatrixRig.press_light(Vector2.ZERO, yaw)
			if offset == 0
			else MatrixRig.idle(yaw)
		)
		input.pitch = SOME_PITCH if offset % 2 == 0 else -SOME_PITCH
		var plan := fighter.step(input)
		if not MatrixRig.in_air_light(fighter.fought):
			violations.append("tick F + %d: %s" % [offset, _phase_of(fighter.fought)])
			continue
		var arc := plan.state.action_yaw
		var expected := fixed
		if offset < windup:
			expected = Aim.swing_yaw(yaw, side, light.aim_convergence)
		if absf(arc - expected) > HAIR:
			violations.append(
				"tick F + %d: the arc along %.3f, expected %.3f (camera %.3f)"
				% [offset, arc, expected, yaw]
			)
	_assert_no(violations)


# Criterion 1, the body: the air's control and gravity move it during the strike, and no command
# leaves the slot: a jump pressed in the recovery, with the double jump there to give, waits and
# comes out on the tick the strike ends, F + 33.
func test_the_body_keeps_the_airs_rules_and_a_command_waits_for_the_strikes_end() -> void:
	var fighter := _fighter(60)
	_jump_over_a_pit(fighter)
	var fire := fighter.tick()
	var end := fire + _swing_ticks(60)
	var press := end - 7
	var violations: Array[String] = []
	var speed_before := 0.0
	var fall_before := fighter.rig.velocity.y
	while fighter.tick() < end:
		var tick := fighter.tick()
		var input := MatrixRig.walk(FORWARD)
		if tick == fire:
			input = MatrixRig.press_light(FORWARD)
		elif tick == press:
			input = MovementRig.press_jump_toward(FORWARD)
		fighter.step(input)
		var speed := fighter.horizontal_speed()
		var gained := speed - speed_before
		if gained <= 0.0 or gained > AIR_ACCEL_PER_TICK_AT_60 + 1e-3:
			violations.append("tick %d: the push gained %.3f m/s" % [tick, gained])
		speed_before = speed
		if fighter.rig.velocity.y >= fall_before:
			violations.append("tick %d: no gravity, %.3f m/s" % [tick, fighter.rig.velocity.y])
		fall_before = fighter.rig.velocity.y
		if fighter.state().double_jump_tick != FighterState.NEVER:
			violations.append("tick %d: the double jump came out of the strike" % tick)
		if tick >= press:
			if fighter.state().buffered_command != FighterCommand.JUMP:
				violations.append("tick %d: the jump left the slot" % tick)
	_assert_no(violations)
	_assert_stamp(MatrixRig.air_light_tick(fighter.state()), fire, "air_light_tick")
	fighter.step(MatrixRig.idle())
	_assert_none(fighter.fought)
	_assert_stamp(fighter.state().double_jump_tick, end, "double_jump_tick")

# --- Criterion 2: in the air, only the light ---


# Criterion 2: the charged, the guard break and the parry pressed in the air do not come out and
# pay nothing: the press waits in the slot for the 150 ms, from P to P + 9, and is gone on P + 10;
# they spend no strike either.
func test_in_the_air_the_charged_the_guard_break_and_the_parry_wait_in_the_slot(
	command: StringName,
	_test_parameters := [[CHARGED], [GUARD_BREAK], [PARRY]],
) -> void:
	var fighter := _fighter(60)
	_jump_over_a_pit(fighter)
	fighter.rest(2)
	var press := fighter.tick()
	var violations: Array[String] = []
	for offset: int in BUFFER_TICKS[60] + 1:
		fighter.step(_press(command) if offset == 0 else MatrixRig.idle())
		var state := fighter.fought
		if state.action != FighterState.Action.NONE:
			violations.append("tick P + %d: %s" % [offset, _phase_of(state)])
		if state.buffered_command != command or state.buffered_tick != press:
			violations.append(
				"tick P + %d: slot (%s, %d)" % [offset, state.buffered_command, state.buffered_tick]
			)
	fighter.step(MatrixRig.idle())
	_assert_no(violations)
	_assert_none(fighter.fought)
	_assert_empty_slot(fighter.fought)
	_assert_stamp(fighter.fought.stamina_spent_tick, FighterState.NEVER, "stamina_spent_tick")
	_assert_stamp(MatrixRig.air_light_tick(fighter.fought), FighterState.NEVER, "air_light_tick")


# Criterion 2: pressed in the air within 150 ms of the first tick standing, each of them comes out
# on that tick, the first that starts on the floor.
func test_pressed_in_the_air_they_come_out_on_the_first_tick_standing(
	command: StringName,
	ticks_before: int,
	_test_parameters := [[CHARGED, 1], [CHARGED, 9], [GUARD_BREAK, 9], [PARRY, 9]],
) -> void:
	var fighter := _fighter(60)
	var jump := fighter.tick()
	var first_floor_tick := jump + _jump_ticks(60) + 1
	var press := first_floor_tick - ticks_before
	fighter.step(MovementRig.press_jump())
	while fighter.tick() < first_floor_tick:
		fighter.step(_press(command) if fighter.tick() == press else MatrixRig.idle())
		_assert_none(fighter.fought)
	assert_bool(fighter.state().on_floor).override_failure_message("not landed yet").is_true()
	fighter.step(MatrixRig.idle())
	var state := fighter.fought
	var message := "tick %d: %s" % [first_floor_tick, MatrixRig.matrix_line(state)]
	assert_int(state.action_since).override_failure_message(message).is_equal(first_floor_tick)
	if command == PARRY:
		assert_int(state.action).override_failure_message(message).is_equal(
			FighterState.Action.PARRY
		)
	else:
		_assert_fired(state, first_floor_tick, command)
	_assert_empty_slot(state)


# Criterion 2: in the air the guard never rises, however long the button is held.
func test_in_the_air_the_guard_never_rises() -> void:
	var fighter := _fighter(60)
	_jump_over_a_pit(fighter)
	var violations: Array[String] = []
	for _tick: int in 40:
		fighter.step(MatrixRig.hold_guard())
		if fighter.fought.action != FighterState.Action.NONE:
			violations.append("tick %d: %s" % [fighter.tick() - 1, _phase_of(fighter.fought)])
	_assert_no(violations)


# Criterion 2, the tie: in the air, with the strike free, the charged, the guard break or the
# parry pressed on the same tick as the light keeps the slot, by the order of always, and the
# light is lost: no strike comes out, then or later, and none is spent.
func test_in_the_air_a_stronger_key_pressed_with_the_light_keeps_the_slot_and_the_light_is_lost(
	command: StringName,
	_test_parameters := [[CHARGED], [GUARD_BREAK], [PARRY]],
) -> void:
	var fighter := _fighter(60)
	_jump_over_a_pit(fighter)
	fighter.rest(2)
	var press := fighter.tick()
	var violations: Array[String] = []
	for offset: int in BUFFER_TICKS[60] + 1:
		var input := MatrixRig.idle()
		if offset == 0:
			input = MatrixRig.touching(MatrixRig.press_light(), command)
		fighter.step(input)
		var state := fighter.fought
		if state.action != FighterState.Action.NONE:
			violations.append("tick P + %d: %s" % [offset, _phase_of(state)])
		if state.buffered_command != command or state.buffered_tick != press:
			violations.append(
				"tick P + %d: slot (%s, %d)" % [offset, state.buffered_command, state.buffered_tick]
			)
	fighter.step(MatrixRig.idle())
	_assert_no(violations)
	_assert_none(fighter.fought)
	_assert_empty_slot(fighter.fought)
	_assert_stamp(MatrixRig.air_light_tick(fighter.fought), FighterState.NEVER, "air_light_tick")

# --- Criterion 8: one strike per impulse ---


# None: in the air with no impulse at all, the light does not come out: the press waits in the
# slot for the 150 ms and is dropped.
func test_with_no_impulse_the_light_in_the_air_waits_and_is_dropped(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var fighter := _fighter(tickrate)
	_in_the_air_by_hand(fighter)
	fighter.rest(2)
	assert_bool(MatrixRig.strike_free(fighter.state())).is_false()
	_assert_the_light_waits_and_is_dropped(fighter)


# One: after the strike that descends, another light in the same flight does not come out: the
# press waits in the slot for the 150 ms and is dropped, and nothing more is paid.
func test_a_second_light_in_the_same_flight_waits_for_the_next_impulse(
	tickrate: int,
	_test_parameters := [[30], [60]],
) -> void:
	var fighter := _fighter(tickrate)
	_jump_over_a_pit(fighter)
	var fire := _assert_the_light_fires_as_the_strike(fighter)
	while fighter.tick() < fire + _swing_ticks(tickrate):
		fighter.step(MatrixRig.idle())
	_assert_the_light_waits_and_is_dropped(fighter)
	_assert_stamp(fighter.state().stamina_spent_tick, fire, "stamina_spent_tick")


# Limit: the second light pressed during the strike waits like any command, and when the strike
# ends inside its window it still does not come out: the flight's strike is spent.
func test_a_light_pressed_during_the_strike_does_not_chain_another_in_the_same_flight() -> void:
	var fighter := _fighter(60)
	_jump_over_a_pit(fighter)
	var fire := _assert_the_light_fires_as_the_strike(fighter)
	var end := fire + _swing_ticks(60)
	var press := end - 3
	var violations: Array[String] = []
	while fighter.tick() <= press + BUFFER_TICKS[60] + 1:
		var tick := fighter.tick()
		fighter.step(MatrixRig.press_light() if tick == press else MatrixRig.idle())
		if tick >= end and fighter.fought.action != FighterState.Action.NONE:
			violations.append("tick %d: %s" % [tick, _phase_of(fighter.fought)])
	_assert_no(violations)
	_assert_empty_slot(fighter.fought)
	_assert_stamp(MatrixRig.air_light_tick(fighter.state()), fire, "air_light_tick")


# Many, the jump from the floor: with the last flight's strike spent, the jump at T is an impulse,
# stamped on T, and the light on T + 1 is the strike that descends.
func test_the_jump_from_the_floor_gives_the_flight_a_strike() -> void:
	var fighter := _fighter(60)
	fighter.rest(3)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	var jump := fighter.tick()
	fighter.step(MovementRig.press_jump())
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), jump, "impulse_tick")
	_assert_the_light_fires_as_the_strike(fighter)


# Many, the ledge: with the strike spent, the body that walks off a ledge on X has an impulse
# stamped on X.
func test_falling_off_a_ledge_gives_the_flight_a_strike() -> void:
	var fighter := _fighter(60)
	fighter.rest(3)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	fighter.rig.floor_on = false
	var ledge := fighter.tick()
	fighter.step(MatrixRig.idle())
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), ledge, "impulse_tick")
	_assert_the_light_fires_as_the_strike(fighter)


# Many, the dash that leaves a ledge: the body leaves the floor standing, in its dash, and the
# flight that follows the dash has a strike; in the dash itself the light does not come out.
func test_a_dash_that_leaves_a_ledge_gives_the_flight_a_strike() -> void:
	var fighter := _fighter(60)
	fighter.rest(3)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	var spent := MatrixRig.air_light_tick(fighter.state())
	fighter.step(MovementRig.press_dash_toward(FORWARD))
	assert_int(fighter.state().mode).override_failure_message("no dash").is_equal(
		FighterState.Mode.DASH
	)
	fighter.rig.floor_on = false
	for _step: int in 30:
		if fighter.state().mode == FighterState.Mode.AIR:
			break
		fighter.step(MatrixRig.idle())
		assert_bool(Combat.swinging(fighter.fought)).is_false()
	assert_int(fighter.state().mode).override_failure_message("the dash never ended in the air") \
			.is_equal(FighterState.Mode.AIR)
	assert_int(MatrixRig.impulse_tick(fighter.state())) \
			.override_failure_message("the dash off the ledge stamped no impulse") \
			.is_greater(spent)
	_assert_the_light_fires_as_the_strike(fighter)


# Many, the double jump: in the air with the strike spent the light waits; the double jump at D is
# an impulse, stamped on D, and the light on D + 1 is the strike that descends.
func test_the_double_jump_gives_the_flight_a_strike() -> void:
	var fighter := _fighter(60)
	_in_the_air_by_hand(fighter)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	fighter.step(MatrixRig.press_light())
	_assert_none(fighter.fought)
	var double_jump := fighter.tick()
	fighter.step(MovementRig.press_jump())
	_assert_stamp(fighter.state().double_jump_tick, double_jump, "double_jump_tick")
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), double_jump, "impulse_tick")
	_assert_the_light_fires_as_the_strike(fighter)


# Many, the wall jump (criterion 9): with the strike spent, the wall jump at T is an impulse,
# stamped on T, and the light on T + 1 is the strike that descends, in the wall jump's flight.
func test_the_wall_jump_gives_the_flight_a_strike_from_the_next_tick() -> void:
	var fighter := _fighter(60)
	_run_on_wall_a(fighter)
	fighter.rest(3)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	var wall_jump := fighter.tick()
	fighter.step(MovementRig.press_jump())
	_assert_stamp(fighter.state().wall_jump_tick, wall_jump, "wall_jump_tick")
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), wall_jump, "impulse_tick")
	var fire := _assert_the_light_fires_as_the_strike(fighter)
	assert_int(fire).is_equal(wall_jump + 1)


# Many, the release by the distance (criterion 9): leaving the floor pulled is no impulse, and the
# release at T is one, stamped on T: the light on T + 1 is the strike that descends.
func test_the_release_by_the_distance_gives_the_flight_a_strike() -> void:
	var fighter := _fighter(60)
	fighter.rest(3)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	var before := MatrixRig.impulse_tick(fighter.state())
	_fire_the_grapple(fighter, POINT_UP_AHEAD)
	_until_pulled(fighter, 10)
	fighter.rest(3)
	assert_bool(fighter.state().on_floor).override_failure_message("the pull lifted nobody") \
			.is_false()
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), before, "impulse_tick in the pull")
	var release := _until_released(fighter, 120)
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), release, "impulse_tick")
	_assert_the_light_fires_as_the_strike(fighter)


# Many, the release by the jump: the jump pressed in the pull only releases, spent in the release,
# and that release is an impulse too.
func test_the_release_by_the_jump_gives_the_flight_a_strike() -> void:
	var fighter := _fighter(60)
	fighter.rest(3)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	_fire_the_grapple(fighter, POINT_UP_AHEAD)
	_until_pulled(fighter, 10)
	fighter.rest(4)
	var release := fighter.tick()
	fighter.step(MovementRig.press_jump())
	_assert_stamp(fighter.state().grapple_end_tick, release, "grapple_end_tick")
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), release, "impulse_tick")
	_assert_the_light_fires_as_the_strike(fighter)


# Many, the release by the block: a wall across the pull stops the body, the grapple lets go on
# the next tick, and that release is an impulse too.
func test_the_release_by_the_block_gives_the_flight_a_strike() -> void:
	var fighter := _fighter(60)
	fighter.rig.floor_on = false
	fighter.rig.airborne(HIGH, Vector3.ZERO)
	fighter.rig.add_wall(Vector3.BACK, BLOCKER_Z, BLOCKER)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	_fire_the_grapple(fighter, HIGH + Vector3(0.0, 0.0, -PULL_AHEAD_M))
	var release := _until_released(fighter, 120)
	assert_float(fighter.feet().z).override_failure_message("the pull never met the wall") \
			.is_equal_approx(BLOCKER_Z, PLACE_HAIR)
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), release, "impulse_tick")
	_assert_the_light_fires_as_the_strike(fighter)


# Limit: impulses do not add up. A jump and a double jump with no strike between them give one
# strike: after it, the next light of the flight waits and is dropped.
func test_two_impulses_without_a_strike_give_one_strike() -> void:
	var fighter := _fighter(60)
	var jump := _jump_over_a_pit(fighter)
	fighter.rest(4)
	var double_jump := fighter.tick()
	fighter.step(MovementRig.press_jump())
	_assert_stamp(fighter.state().double_jump_tick, double_jump, "double_jump_tick")
	assert_int(double_jump).is_greater(jump)
	var fire := _assert_the_light_fires_as_the_strike(fighter)
	while fighter.tick() < fire + _swing_ticks(60):
		fighter.step(MatrixRig.idle())
	_assert_the_light_waits_and_is_dropped(fighter)
	assert_float(fighter.stamina()).override_failure_message("a second strike was paid") \
			.is_greater_equal(STAMINA_MAX - DOUBLE_JUMP_COST - LIGHT_COST - HAIR)


# Limit: the double jump after the strike renews it, in the same flight: jump, strike, double
# jump, strike.
func test_the_double_jump_after_the_strike_gives_another_in_the_same_flight() -> void:
	var fighter := _fighter(60)
	_jump_over_a_pit(fighter)
	var fire := _assert_the_light_fires_as_the_strike(fighter)
	while fighter.tick() < fire + _swing_ticks(60):
		fighter.step(MatrixRig.idle())
	var double_jump := fighter.tick()
	fighter.step(MovementRig.press_jump())
	_assert_stamp(fighter.state().double_jump_tick, double_jump, "double_jump_tick")
	var second := _assert_the_light_fires_as_the_strike(fighter)
	assert_int(second).is_equal(double_jump + 1)
	assert_float(fighter.stamina()).is_equal_approx(
		STAMINA_MAX - 2.0 * LIGHT_COST - DOUBLE_JUMP_COST,
		HAIR,
	)


# Failure, the coyote: the full jump inside the coyote window is the ledge's impulse, not a new
# one: the stamp stays on the tick the body left the floor.
func test_the_coyote_jump_is_the_ledges_impulse() -> void:
	var fighter := _fighter(60)
	fighter.rest(3)
	fighter.rig.floor_on = false
	var ledge := fighter.tick()
	fighter.step(MatrixRig.idle())
	fighter.step(MatrixRig.idle())
	var coyote := fighter.tick()
	assert_int(coyote - ledge).is_less_equal(COYOTE_TICKS)
	var plan := fighter.step(MovementRig.press_jump())
	assert_float(plan.velocity.y).override_failure_message("not the full jump").is_equal_approx(
		fighter.config().jump_speed,
		HAIR,
	)
	assert_int(fighter.state().jumps_used).is_equal(1)
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), ledge, "impulse_tick")
	_assert_the_light_fires_as_the_strike(fighter)


# Failure, another fighter's head: falling onto it and sliding off it are no impulses. With the
# strike spent, the light waits on the head and after it, and the stamp never moves.
func test_a_head_gives_no_strike() -> void:
	var fighter := _fighter(60)
	var body := fighter.rig
	body.floor_on = false
	body.add_head(Vector3.ZERO, HEAD_TOP_M)
	body.airborne(ONTO_THE_HEAD, Vector3(0.0, -2.0, 0.0))
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	var before := MatrixRig.impulse_tick(fighter.state())
	var on_head := false
	for _step: int in 60:
		fighter.step(MatrixRig.idle())
		if body.last_facts.floor_is_fighter:
			on_head = true
			break
	assert_bool(on_head).override_failure_message("never landed on the head").is_true()
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), before, "impulse_tick on the head")
	fighter.step(MatrixRig.press_light())
	_assert_none(fighter.fought)
	var left := false
	for _step: int in 60:
		fighter.step(MatrixRig.idle())
		if not body.last_facts.floor_is_fighter and not fighter.state().on_floor:
			left = true
			break
	assert_bool(left).override_failure_message("never slid off the head").is_true()
	fighter.rest(BUFFER_TICKS[60] + 1)
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), before, "impulse_tick off the head")
	_assert_the_light_waits_and_is_dropped(fighter)


# Criterion 1, another fighter's head: the head is air for the rules (movimento.md, "O corpo";
# glossario.md, "No ar"), so with the flight's strike free the light pressed on it is the strike
# that descends (combate.md, "Quando sai": "sai em cima da cabeça de outro lutador, que é ar").
func test_on_another_fighters_head_the_light_with_a_strike_is_the_strike_that_descends() -> void:
	var fighter := _fighter(60)
	var body := fighter.rig
	body.floor_on = false
	body.add_head(Vector3.ZERO, HEAD_TOP_M)
	body.airborne(ONTO_THE_HEAD, Vector3(0.0, -2.0, 0.0))
	MatrixRig.give_strike(fighter.state(), fighter.tick())
	var on_head := false
	for _step: int in 60:
		fighter.step(MatrixRig.idle())
		if body.last_facts.floor_is_fighter:
			on_head = true
			break
	assert_bool(on_head).override_failure_message("never landed on the head").is_true()
	assert_bool(Movement.stands(fighter.state())).override_failure_message("a head is standing") \
			.is_false()
	_assert_the_light_fires_as_the_strike(fighter)


# Failure, the end of the wall run: the run gives no strike. Entered with the strike spent, it
# ends where the face ends, and in the fall that follows the light waits and is dropped.
func test_the_end_of_the_wall_run_gives_no_strike() -> void:
	var fighter := _fighter(60)
	var wall := fighter.rig.add_wall(Vector3.RIGHT, 0.0, WALL_A)
	wall.along_max = WALL_END_ALONG_M
	_run_on_wall_a(fighter, false)
	MatrixRig.spend_strike(fighter.state(), fighter.tick())
	var before := MatrixRig.impulse_tick(fighter.state())
	for _step: int in 120:
		if fighter.state().mode != FighterState.Mode.WALL_RUN:
			break
		fighter.step(MatrixRig.idle())
	assert_int(fighter.state().mode).override_failure_message("the run never ended").is_equal(
		FighterState.Mode.AIR
	)
	_assert_stamp(MatrixRig.impulse_tick(fighter.state()), before, "impulse_tick")
	_assert_the_light_waits_and_is_dropped(fighter)


# Limit: the wall run spends no strike either. Entered with the flight's strike free, it ends
# where the face ends, and the light pressed in the fall is the strike that descends.
func test_the_wall_run_does_not_spend_the_strike() -> void:
	var fighter := _fighter(60)
	var wall := fighter.rig.add_wall(Vector3.RIGHT, 0.0, WALL_A)
	wall.along_max = WALL_END_ALONG_M
	fighter.rig.floor_on = false
	fighter.rig.airborne(WALL_APPROACH, WALL_VELOCITY)
	MatrixRig.give_strike(fighter.state(), fighter.tick())
	var entered := false
	for _step: int in 240:
		fighter.step(MatrixRig.idle())
		if fighter.state().mode == FighterState.Mode.WALL_RUN:
			entered = true
		elif entered:
			break
	assert_bool(entered).override_failure_message("never ran on the wall").is_true()
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	_assert_the_light_fires_as_the_strike(fighter)


# Failure: a strike cut by a hit taken stays spent, because it paid its 8. The fighter strikes in
# the air, a light reaches it in its windup, and after the hitstun, still in the same flight, its
# light waits and is dropped; a fighter that had not struck has its strike after the same hit.
func test_a_strike_cut_by_a_hit_stays_spent(
	struck: bool,
	_test_parameters := [[true], [false]],
) -> void:
	var jump := FIRST_TICK + 20
	var strike := jump + 1
	var press := jump - CONTACT_OFFSET + 6
	var contact := press + CONTACT_OFFSET
	var flyer := Player.new(PI)
	flyer.press(jump, FighterCommand.JUMP)
	if struck:
		flyer.press(strike, FighterCommand.LIGHT_ATTACK)
	var attacker := Player.new(0.0)
	attacker.press(press, FighterCommand.LIGHT_ATTACK)
	var duel := Duel.new()
	duel.add(_duel_rig(TARGET_NAME, FAR, PI), flyer.input)
	duel.add(_duel_rig(ATTACKER_NAME, Vector3.ZERO), attacker.input)
	duel.run_through(jump)
	duel.fighter(TARGET).rig.floor_on = false
	# The photo of the attacker's third active tick shows the flyer under its blade's tip.
	MatrixRig.run_staged(duel, contact, TARGET, ATTACKER, Vector3(0.0, 0.0, -2.0), _swing_yaw(0.0))
	var free := contact + HITSTUN_TICKS + HITSTOP_TICKS
	flyer.press(free, FighterCommand.LIGHT_ATTACK)
	duel.run_through(free + BUFFER_TICKS[60] + 2)
	if struck:
		_assert_fired(duel.row_at(strike).fought[TARGET], strike, AIR_LIGHT)
	var hit := duel.row_at(contact + 1).fought[TARGET]
	assert_int(hit.action).override_failure_message(MatrixRig.matrix_line(hit)).is_equal(
		FighterState.Action.HITSTUN
	)
	assert_int(duel.row_at(free - 1).fought[TARGET].action).is_equal(FighterState.Action.HITSTUN)
	assert_int(duel.row_at(free).ends[TARGET].mode).is_equal(FighterState.Mode.AIR)
	var fires := MatrixRig.fire_ticks(duel, TARGET, contact, AIR_LIGHT)
	if struck:
		assert_array(fires).override_failure_message("a second strike fired on %s" % [fires]) \
				.is_empty()
		_assert_none(duel.row_at(free).fought[TARGET])
		_assert_slot(duel.row_at(free).fought[TARGET], FighterCommand.LIGHT_ATTACK, free)
		_assert_empty_slot(duel.row_at(free + BUFFER_TICKS[60] + 1).fought[TARGET])
	else:
		assert_array(fires).is_equal([free])

# --- Criterion 9: the wall's strike and the release's ---


# Criterion 9 (a): on the wall, the jump and the light pressed on the same tick T: the jump keeps
# the slot and is the wall jump at T, the light is lost, and no strike comes out afterwards unless
# the light is pressed again; pressed again, it is the strike that descends.
func test_the_light_pressed_with_the_wall_jump_is_lost_and_pressed_again_it_strikes() -> void:
	var fighter := _fighter(60)
	_run_on_wall_a(fighter)
	fighter.rest(3)
	var wall_jump := fighter.tick()
	fighter.step(MatrixRig.press_light_with(true, false, false))
	_assert_none(fighter.fought)
	_assert_stamp(fighter.state().wall_jump_tick, wall_jump, "wall_jump_tick")
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	_assert_empty_slot(fighter.state())
	var violations: Array[String] = []
	for _step: int in BUFFER_TICKS[60] + 3:
		fighter.step(MatrixRig.idle())
		if fighter.fought.action != FighterState.Action.NONE:
			violations.append("tick %d: %s" % [fighter.tick() - 1, _phase_of(fighter.fought)])
	_assert_no(violations)
	_assert_the_light_fires_as_the_strike(fighter)


# The approach of criterion 9 (b): in the air with the double jump spent, flying into the wall.
# Returns the entry tick of the run; `jump_at` and `light_at`, when not NEVER, are the ticks of
# the two presses.
func _enter_the_wall_with_the_double_jump_spent(
	fighter: MatrixRig,
	jump_at: int,
	light_at: int,
	until: int,
) -> int:
	var body := fighter.rig
	body.floor_on = false
	body.add_wall(Vector3.RIGHT, 0.0, WALL_A)
	body.airborne(WALL_APPROACH, WALL_VELOCITY)
	fighter.step(MovementRig.press_jump())
	var used := fighter.state().jumps_used
	assert_int(used).override_failure_message("the double jump is not spent").is_equal(2)
	var entry := FighterState.NEVER
	while fighter.tick() <= until:
		var tick := fighter.tick()
		var input := MatrixRig.idle()
		if tick == jump_at:
			input = MovementRig.press_jump()
		elif tick == light_at:
			input = MatrixRig.press_light()
		fighter.step(input)
		if entry == FighterState.NEVER and fighter.state().mode == FighterState.Mode.WALL_RUN:
			entry = tick
	return entry


# Criterion 9 (b): one slot. A jump waits in the slot since T - 2, with the double jump spent, and
# the body enters the wall on T - 1; the light pressed on T, the run's first tick, takes the slot
# from the jump: the wall jump does not come out, and the slot holds the light since T. Without
# the light, the kept jump is the wall jump on T.
func test_the_light_pressed_over_a_waiting_jump_takes_the_slot_and_the_wall_jump_does_not_come_out(
	with_the_light: bool,
	_test_parameters := [[true], [false]],
) -> void:
	var probe := _fighter(60)
	var entry := _enter_the_wall_with_the_double_jump_spent(
		probe,
		FighterState.NEVER,
		FighterState.NEVER,
		FIRST_TICK + 60,
	)
	assert_int(entry).override_failure_message("the probe never ran on the wall").is_greater(
		FIRST_TICK + 3
	)
	var first_run_tick := entry + 1
	var fighter := _fighter(60)
	var entered := _enter_the_wall_with_the_double_jump_spent(
		fighter,
		first_run_tick - 2,
		first_run_tick if with_the_light else FighterState.NEVER,
		first_run_tick,
	)
	assert_int(entered).is_equal(entry)
	var state := fighter.state()
	if with_the_light:
		_assert_none(fighter.fought)
		_assert_slot(state, FighterCommand.LIGHT_ATTACK, first_run_tick)
		_assert_stamp(state.wall_jump_tick, FighterState.NEVER, "wall_jump_tick")
		assert_int(state.mode).override_failure_message("the wall jump came out").is_equal(
			FighterState.Mode.WALL_RUN
		)
	else:
		_assert_stamp(state.wall_jump_tick, first_run_tick, "wall_jump_tick")
		assert_int(state.mode).is_equal(FighterState.Mode.AIR)


# Criterion 9: the release's strike. The pull lets go by the distance on T; the light pressed in
# the pull from T - 8 to T waits in the slot, does not come out in the pull, and fires on T + 1 as
# the strike that descends; pressed on T - 9, it is gone on T + 1.
func test_the_light_pressed_in_the_pull_fires_on_the_tick_after_the_release(
	ticks_before_the_release: int,
	fires: bool,
	_test_parameters := [[0, true], [1, true], [8, true], [9, false]],
) -> void:
	var probe := _fighter(60)
	_fire_the_grapple(probe, POINT_UP_AHEAD)
	var release := _until_released(probe, 120)
	var fighter := _fighter(60)
	var fire := _fire_the_grapple(fighter, POINT_UP_AHEAD)
	var press := release - ticks_before_the_release
	assert_int(press).override_failure_message("the pull is too short").is_greater(fire + 6)
	var violations: Array[String] = []
	while fighter.tick() <= release:
		var tick := fighter.tick()
		if tick == press and fighter.state().mode != FighterState.Mode.GRAPPLE:
			violations.append("tick %d: pressed out of the pull" % tick)
		fighter.step(MatrixRig.press_light() if tick == press else MatrixRig.idle())
		if fighter.fought.action != FighterState.Action.NONE:
			violations.append("tick %d: %s in the pull" % [tick, _phase_of(fighter.fought)])
		if tick >= press:
			var state := fighter.fought
			var waiting := state.buffered_command == FighterCommand.LIGHT_ATTACK
			if not waiting or state.buffered_tick != press:
				violations.append(
					"tick %d: slot (%s, %d)" % [tick, state.buffered_command, state.buffered_tick]
				)
	_assert_no(violations)
	_assert_stamp(fighter.state().grapple_end_tick, release, "grapple_end_tick")
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.AIR)
	fighter.step(MatrixRig.idle())
	if fires:
		_assert_fired(fighter.fought, release + 1, AIR_LIGHT)
		_assert_stamp(MatrixRig.air_light_tick(fighter.fought), release + 1, "air_light_tick")
	else:
		_assert_none(fighter.fought)
	_assert_empty_slot(fighter.fought)
