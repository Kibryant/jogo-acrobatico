# Criteria 4 and 5 of TASK-12.5, and what criterion 10 leaves to the state: the wall run and the
# pull of the grapple in the position matrix (combate.md, "A matriz de posição" and "A matriz no
# tick": "Na parede e na puxada, nada" and "O golpe derruba da parede e solta o gancho";
# movimento.md, "Corrida na parede": "Fins da corrida" and "Mesma parede", and "Gancho": "Tempo até
# prender", "Como solta" and "Recarga"; DEC-0050; DEC-0061), through the public interface of
# core/fighter, with MatrixRigs alone or under a Duel with a TickPhoto taken on every tick.
# On the wall and in the pull the hands are busy: no attack, no parry and no guard comes out, and
# the press waits in the one slot for the 150 ms; with the cable of the grapple in the air, flying
# or pulling, the same holds, on the floor too. A move that touches whoever runs on the wall or is
# pulled lands with no defense: the stun from the contact C, frozen from C + 1 to C + h still on
# the wall or on the cable, and on the first tick the movement runs after it, C + 1 + h, the run
# ends as by the lost contact and the grapple lets go as by the distance, the cooldown counting
# from that tick. A move or a grab with the cable still flying drops it on the first tick the
# movement runs from the tick it would attach: max(C + 1 + h, fire + 6).
# The victim's body is elsewhere, on its wall or on its cable; the photo of one tick, the test's
# own, shows it within the attacker's reach (DEC-0051 §1). The cues of criterion 10 read the same
# stamps (visual-e-audio.md, "O golpe que desce na tela": "A queda da parede e a soltura pelo
# golpe": the run's trail ends and the cable goes on C + 1 + h, "pelos carimbos de sempre"), so the
# end-of-tick states asserted here are what the screen shows on those ticks.
# Every number comes from docs/design, cited by section; ticks by hand from the ms.
extends GdUnitTestSuite

const MatrixRig := preload("res://test/core/fighter/matrix_rig.gd")
const Player := preload("res://test/core/fighter/grab_player.gd")
const MovementRig := preload("res://test/core/fighter/movement_rig.gd")
const Duel := preload("res://test/core/fighter/duel.gd")

const FIRST_TICK := 1000 # any tick: the rules read stamps, not counts (visao-geral.md)
# The moves' IDs (glossario.md).
const LIGHT := &"light_attack"
const AIR_LIGHT := &"air_light"
const CHARGED := &"charged_attack"
const GUARD_BREAK := MatrixRig.GUARD_BREAK
const PARRY := &"parry"
# The fighters of a Duel by name, the photo's key (DEC-0051 §1), and by index.
const VICTIM_NAME := &"A"
const ATTACKER_NAME := &"B"
const VICTIM := 0
const ATTACKER := 1

# combate.md, "Os golpes e as defesas": the light is 15 / 6 / 12 ticks and takes 12; the charged
# is 42 / 7 / 27 and takes 30; the guard break is 21 / 6 / 24.
const LIGHT_DAMAGE := 12
const CHARGED_DAMAGE := 30
# combate.md, "O tranco e a vantagem": "Leve acerta: 400 ms, 24 ticks"; "Carregado acerta: 700 ms,
# 42 ticks". "O hitstop e o tremor": "Leve acerta: 67 ms, 4 ticks"; "Carregado acerta: 117 ms, 7
# ticks"; "Quebra pega: 67 ms, 4 ticks". "A matriz no tick": "Com o leve, C + 5; com o carregado,
# C + 8".
const LIGHT_HITSTUN_MS := 400
const LIGHT_HITSTUN_TICKS := 24
const LIGHT_HITSTOP_MS := 67
const LIGHT_HITSTOP_TICKS := 4
const CHARGED_HITSTUN_MS := 700
const CHARGED_HITSTUN_TICKS := 42
const CHARGED_HITSTOP_MS := 117
const CHARGED_HITSTOP_TICKS := 7
const GRAB_HITSTOP_TICKS := 4
# combate.md, "O agarrão": "Os dois ficam presos, sem input, até C + 23".
const HELD_UNTIL := 23
const NO_HITSTOP_MS := 0 # a light that freezes nobody: the knock-off on C + 1
const MAX_HEALTH := 100 # partida.md, "A vida sem partida"
# movimento.md, "Perdão": "Buffer de input: 150 ms", 9 ticks at 60, inclusive: a press made on P
# still fires on P + 9 and is gone on P + 10 (combate.md, "Na parede e na puxada, nada").
const BUFFER_MS := 150
const BUFFER_TICKS := 9
# movimento.md, "Gancho": "Tempo até prender: 100 ms", 6 ticks at 60; "Recarga: 6 s", 360 ticks;
# "Velocidade da puxada: 18 m/s"; "Trava: 9 m/s".
const ATTACH_MS := 100
const ATTACH_TICKS := 6
const COOLDOWN_MS := 6000
const COOLDOWN_TICKS := 360
const PULL_SPEED_MPS := 18.0
const BLOCK_SPEED_MPS := 9.0
# movimento.md, "Corrida na parede": "Velocidade na parede: 8 m/s".
const WALL_RUN_SPEED_MPS := 8.0

# The attacker stands at the origin and its move goes down -Z. The photo of one tick shows the
# victim where that tick's slice touches it: 2,0 m dead ahead, under the blade's tip, on the
# light's third active tick, 17 ticks after the press (test/core/fighter/combat_block_test.gd);
# 1,5 m ahead on the charged's first active tick, 42 after it (combate.md, "O toque do
# carregado"); 1,05 m ahead on the fourth slice of the guard break's hand, 24 after it
# (test/core/fighter/combat_grab_test.gd).
const SEEN_BY_THE_LIGHT := Vector3(0.0, 0.0, -2.0)
const LIGHT_CONTACT_OFFSET := 17
const SEEN_BY_THE_CHARGED := Vector3(0.0, 0.0, -1.5)
const CHARGED_CONTACT_OFFSET := 42
const WITHIN_THE_HAND := Vector3(0.0, 0.0, -1.05)
const HAND_CONTACT_OFFSET := 24
# The victim's body is far from the attacker, on its own wall or cable.
const FAR := Vector3(50.0, 0.0, 0.0)
# The wall run's approach of test/core/fighter/movement_wall_test.gd: 0,9 m from the face, 10 m
# up, 2 m/s into it, falling at 6 m/s, 8 m/s along it. The wall faces +X at the victim's x, and
# the run goes along -Z, the face's "along" growing that way.
const WALL_APPROACH := Vector3(0.9, 10.0, 0.0)
const WALL_VELOCITY := Vector3(-2.0, -6.0, -8.0)
const WALL_A := &"ParedeA" # ids as the adapter reports them: node paths relative to the Arena
const WALL_B := &"ParedeB" # another collider in the plane of WALL_A
# Where WALL_A ends and WALL_B begins, along the run: past where the hit is taken, before where
# the hitstun ends. Arithmetic on the run's 8 m/s, not a design number.
const SEAM_ALONG_M := 7.5
# A grapple point about 21 m from the point O, up and ahead: within the 25 m of the reach, and the
# pull of 18 m/s lasts over a second (test/core/fighter/combat_grab_test.gd).
const GRAPPLE_POINT := Vector3(0.0, 12.0, -18.0)
const IN_THE_AIR := Vector3(0.0, 10.0, 0.0) # a body put in the air by hand: arithmetic
const LOOKING_AWAY := 0.0 # the victim's camera looks down -Z, where its point is
const HAIR := 1e-6 # floating-point slack, not a design number
const SPEED_HAIR := 1e-3 # velocities are single-precision vectors
const PLACE_HAIR := 1e-4 # positions are single-precision vectors
# The release tick runs as a free tick on the incoming velocity: within one tick of gravity and
# of control of it (movement_grapple_test.gd), far from zeroed. Arithmetic.
const FREE_TICK_SLACK_MPS := 1.0
const SPARE_TICKS := 12 # ticks a run keeps going past the last event: arithmetic


# The fighters of one scene and their scripts.
class Scene:
	var duel := Duel.new()
	var victim: Player
	var attacker: Player


func _config() -> MovementConfig:
	return MovementRig.load_config(60)


func _fighter(combat: CombatConfig = null) -> MatrixRig:
	var config := combat if combat != null else MatrixRig.load_combat(60)
	return MatrixRig.new(VICTIM_NAME, _config(), config, FIRST_TICK)


# The camera's yaw that sends a move of the configuration the rig loaded along `direction`
# (combate.md, "A espada na mira"): the core turns the move by asin(side / convergence).
func _camera_for(direction: float, move: StringName) -> float:
	var attack: AttackConfig = MatrixRig.load_combat(60).attacks[move]
	return MatrixRig.camera_for(direction, _config().aim_side, attack.aim_convergence)


# The victim standing at `victim_feet`, index 0, and the attacker at the origin, its `move` going
# down -Z, index 1. Nobody has pressed anything yet.
func _scene(
	move := LIGHT,
	combat: CombatConfig = null,
	victim_feet := FAR,
	victim_yaw := LOOKING_AWAY,
) -> Scene:
	var config := combat if combat != null else MatrixRig.load_combat(60)
	var scene := Scene.new()
	scene.victim = Player.new(victim_yaw)
	scene.attacker = Player.new(_camera_for(0.0, move))
	scene.duel.add(
		MatrixRig.new(VICTIM_NAME, _config(), config, FIRST_TICK, victim_feet, victim_yaw),
		scene.victim.input,
	)
	scene.duel.add(
		MatrixRig.new(ATTACKER_NAME, _config(), config, FIRST_TICK, Vector3.ZERO, 0.0),
		scene.attacker.input,
	)
	return scene


func _assert_no(violations: Array[String]) -> void:
	assert_array(violations).override_failure_message(MatrixRig.brief(violations)).is_empty()


func _row(scene: Scene, tick: int) -> Duel.Row:
	var row := scene.duel.row_at(tick)
	assert_object(row).override_failure_message("tick %d was not run" % tick).is_not_null()
	if row == null:
		return scene.duel.rows[scene.duel.rows.size() - 1]
	return row


func _horizontal(velocity: Vector3) -> Vector3:
	return Vector3(velocity.x, 0.0, velocity.z)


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


# One touch, by its command, with nothing else pressed.
func _press(command: StringName) -> TickInput:
	return MatrixRig.touching(MatrixRig.idle(), command)


# Puts a body in the air flying into WALL_A, which faces +X at the body's x, and idles the
# stepper until the run starts. Returns the entry tick, the first whose state is the wall run.
func _run_on_the_wall(body: MovementRig, step: Callable, state: Callable) -> int:
	body.floor_on = false
	if body.walls.is_empty():
		body.add_wall(Vector3.RIGHT, body.position.x, WALL_A)
	body.airborne(body.position + WALL_APPROACH, WALL_VELOCITY)
	for _step: int in 120:
		step.call()
		var now: FighterState = state.call()
		if now.mode == FighterState.Mode.WALL_RUN:
			return body.tick - 1
	fail("never started a wall run")
	return -1


# A fighter alone on its wall run. Returns the entry tick.
func _alone_on_the_wall(fighter: MatrixRig) -> int:
	return _run_on_the_wall(
		fighter.rig,
		func() -> void:
			fighter.step(MatrixRig.idle()),
		fighter.state,
	)


# The victim of a scene on its wall run, the attacker idling. Returns the entry tick.
func _victim_on_the_wall(scene: Scene) -> int:
	var victim := scene.duel.fighter(VICTIM)
	return _run_on_the_wall(
		victim.rig,
		func() -> void:
			scene.duel.step(),
		victim.state,
	)


# A fighter alone fires the grapple now, the ray finding `point` from its feet. Returns the fire
# tick, on which the hook bit.
func _fire_alone(fighter: MatrixRig, point := GRAPPLE_POINT) -> int:
	fighter.rig.aim_hit = true
	fighter.rig.aim_point = fighter.feet() + point
	var fire := fighter.tick()
	fighter.step(MovementRig.press_grapple())
	var fired := fighter.state().grapple_fired_tick
	assert_int(fired).override_failure_message("the hook did not bite").is_equal(fire)
	return fire


# The victim of a scene fires the grapple on `fire`, a tick still to run, the ray finding the
# point up and ahead of its feet.
func _victim_fires_on(scene: Scene, fire: int) -> void:
	var body := scene.duel.fighter(VICTIM).rig
	body.aim_hit = true
	body.aim_point = body.position + GRAPPLE_POINT
	scene.victim.press(fire, FighterCommand.GRAPPLE)


# The attacker presses `move` so that its slice touches on `contact`, and the photo of that tick
# shows the victim under it. Runs the duel through the contact tick.
func _strike_on(scene: Scene, contact: int, move := LIGHT) -> void:
	var offset := LIGHT_CONTACT_OFFSET
	var seen := SEEN_BY_THE_LIGHT
	if move == CHARGED:
		offset = CHARGED_CONTACT_OFFSET
		seen = SEEN_BY_THE_CHARGED
	elif move == GUARD_BREAK:
		offset = HAND_CONTACT_OFFSET
		seen = WITHIN_THE_HAND
	assert(contact - offset >= scene.duel.tick(), "the press of the move is already past")
	scene.attacker.press(contact - offset, move)
	var row := MatrixRig.run_staged(scene.duel, contact, VICTIM, ATTACKER, seen)
	var stamp := row.fought[ATTACKER]
	var touch := "tick %d: contact (%d, %s, %s)" % [
		contact,
		stamp.contact_tick,
		stamp.contact_target,
		stamp.contact_move,
	]
	assert_int(stamp.contact_tick).override_failure_message(touch).is_equal(contact)
	assert_str(String(stamp.contact_target)).override_failure_message(touch).is_equal(
		String(VICTIM_NAME)
	)


# The victim took the contact at `contact` with no defense: on contact + 1 it is in the hitstun
# with the damage and the hurt stamp, and it is frozen from contact + 1 to contact + hitstop and
# on no other tick up to `last`.
func _assert_hit(scene: Scene, contact: int, damage: int, hitstop: int, last: int) -> void:
	var state := _row(scene, contact + 1).fought[VICTIM]
	var message := "tick %d: the victim is %s, expected the hit of the contact at %d" % [
		contact + 1,
		MatrixRig.matrix_line(state),
		contact,
	]
	assert_int(state.action).override_failure_message(message).is_equal(FighterState.Action.HITSTUN)
	assert_int(state.hurt_tick).override_failure_message(message).is_equal(contact)
	assert_int(state.health).override_failure_message(message).is_equal(MAX_HEALTH - damage)
	var from := contact + 1 if hitstop > 0 else FighterState.NEVER
	var to := contact + hitstop if hitstop > 0 else FighterState.NEVER
	_assert_no(MatrixRig.frozen_violations(scene.duel, VICTIM, from, to, last))


# The victim acts again on `free`: in the hitstun on the tick before, no longer on that one.
func _assert_acts_again_on(scene: Scene, free: int) -> void:
	var before := _row(scene, free - 1).fought[VICTIM]
	assert_int(before.action).override_failure_message(MatrixRig.line(before)).is_equal(
		FighterState.Action.HITSTUN
	)
	var after := _row(scene, free).fought[VICTIM]
	assert_int(after.action).override_failure_message(MatrixRig.line(after)).is_not_equal(
		FighterState.Action.HITSTUN
	)


# The cooldown of the grapple counts from `release`: by the core's own answer, the victim cannot
# fire up to the tick before release + 360, and can on it.
func _assert_cooldown_from(scene: Scene, release: int) -> void:
	var ready := release + COOLDOWN_TICKS
	var before := _row(scene, ready - 2).ends[VICTIM]
	assert_bool(Movement.can_grapple(before, ready - 1, _config())) \
			.override_failure_message("the grapple is ready on %d, one tick early" % (ready - 1)) \
			.is_false()
	var on_time := _row(scene, ready - 1).ends[VICTIM]
	assert_bool(Movement.can_grapple(on_time, ready, _config())) \
			.override_failure_message("the grapple is not ready on %d" % ready) \
			.is_true()

# --- The conversions ---


func test_the_ms_of_the_wall_and_the_pull_are_these_ticks_at_60() -> void:
	assert_int(Ticks.from_ms(LIGHT_HITSTUN_MS, 60)).is_equal(LIGHT_HITSTUN_TICKS)
	assert_int(Ticks.from_ms(LIGHT_HITSTOP_MS, 60)).is_equal(LIGHT_HITSTOP_TICKS)
	assert_int(Ticks.from_ms(CHARGED_HITSTUN_MS, 60)).is_equal(CHARGED_HITSTUN_TICKS)
	assert_int(Ticks.from_ms(CHARGED_HITSTOP_MS, 60)).is_equal(CHARGED_HITSTOP_TICKS)
	assert_int(Ticks.from_ms(BUFFER_MS, 60)).is_equal(BUFFER_TICKS)
	assert_int(Ticks.from_ms(ATTACH_MS, 60)).is_equal(ATTACH_TICKS)
	assert_int(Ticks.from_ms(COOLDOWN_MS, 60)).is_equal(COOLDOWN_TICKS)
	# The 3 ticks of the cable and the 180 of the cooldown at 30, exact.
	assert_int(Ticks.from_ms(ATTACH_MS, 30)).is_equal(3)
	assert_int(Ticks.from_ms(COOLDOWN_MS, 30)).is_equal(180)

# --- Criterion 4: on the wall and in the pull, nothing ---


# The press of `command` made now does not come out for the whole window: no action, the slot
# holding it from P to P + 9, and gone on P + 10; nothing is paid and no strike is spent. Every
# one of those ticks must end in `mode`.
func _assert_the_press_waits(fighter: MatrixRig, command: StringName, mode: int) -> void:
	var press := fighter.tick()
	var paid_before := fighter.state().stamina_spent_tick
	var struck_before := MatrixRig.air_light_tick(fighter.state())
	var violations: Array[String] = []
	for offset: int in BUFFER_TICKS + 1:
		fighter.step(_press(command) if offset == 0 else MatrixRig.idle())
		var state := fighter.fought
		if state.action != FighterState.Action.NONE:
			violations.append("tick P + %d: %s" % [offset, MatrixRig.line(state)])
		if state.buffered_command != command or state.buffered_tick != press:
			violations.append(
				"tick P + %d: slot (%s, %d)" % [offset, state.buffered_command, state.buffered_tick]
			)
		if fighter.state().mode != mode:
			violations.append(
				"tick P + %d: ends in %s" % [offset, MatrixRig.mode_name(fighter.state().mode)]
			)
	fighter.step(MatrixRig.idle())
	_assert_no(violations)
	var after := fighter.fought
	assert_int(after.action).override_failure_message(MatrixRig.line(after)).is_equal(
		FighterState.Action.NONE
	)
	_assert_slot(after, FighterCommand.NONE, FighterState.NEVER)
	assert_int(after.stamina_spent_tick).override_failure_message("something was paid").is_equal(
		paid_before
	)
	assert_int(MatrixRig.air_light_tick(after)).override_failure_message("a strike was spent") \
			.is_equal(struck_before)


# Criterion 4: on the wall run no attack and no parry comes out, and the press waits in the slot,
# from P to P + 9, gone on P + 10. The light does not come out even with the flight's strike free:
# the strike that descends fires only in the AIR mode.
func test_on_the_wall_no_attack_and_no_parry_comes_out_and_the_press_waits(
	command: StringName,
	_test_parameters := [[LIGHT], [CHARGED], [GUARD_BREAK], [PARRY]],
) -> void:
	var fighter := _fighter()
	_alone_on_the_wall(fighter)
	fighter.rest(3)
	MatrixRig.give_strike(fighter.state(), fighter.tick())
	_assert_the_press_waits(fighter, command, FighterState.Mode.WALL_RUN)


# Criterion 4: on the wall run the guard never rises, however long the button is held.
func test_on_the_wall_the_guard_never_rises() -> void:
	var fighter := _fighter()
	_alone_on_the_wall(fighter)
	var violations: Array[String] = []
	for _tick: int in 30:
		fighter.step(MatrixRig.hold_guard())
		if fighter.fought.action != FighterState.Action.NONE:
			violations.append("tick %d: %s" % [fighter.tick() - 1, MatrixRig.line(fighter.fought)])
		if fighter.state().mode != FighterState.Mode.WALL_RUN:
			violations.append("tick %d: left the wall" % (fighter.tick() - 1))
	_assert_no(violations)


# Criterion 4: in the pull no attack and no parry comes out, and the press waits in the slot.
func test_in_the_pull_no_attack_and_no_parry_comes_out_and_the_press_waits(
	command: StringName,
	_test_parameters := [[LIGHT], [CHARGED], [GUARD_BREAK], [PARRY]],
) -> void:
	var fighter := _fighter()
	var fire := _fire_alone(fighter)
	while fighter.tick() < fire + ATTACH_TICKS + 3:
		fighter.step(MatrixRig.idle())
	assert_int(fighter.state().mode).override_failure_message("the pull did not start").is_equal(
		FighterState.Mode.GRAPPLE
	)
	MatrixRig.give_strike(fighter.state(), fighter.tick())
	_assert_the_press_waits(fighter, command, FighterState.Mode.GRAPPLE)


# Criterion 4: in the pull the guard never rises.
func test_in_the_pull_the_guard_never_rises() -> void:
	var fighter := _fighter()
	var fire := _fire_alone(fighter)
	var violations: Array[String] = []
	for _tick: int in ATTACH_TICKS + 30:
		fighter.step(MatrixRig.hold_guard())
		if fighter.fought.action != FighterState.Action.NONE:
			violations.append("tick %d: %s" % [fighter.tick() - 1, MatrixRig.line(fighter.fought)])
	_assert_no(violations)
	assert_int(fighter.state().mode).is_equal(FighterState.Mode.GRAPPLE)
	assert_int(fighter.state().grapple_fired_tick).is_equal(fire)


# Criterion 4, the cable in the air: standing on the floor, with the cable flying, no attack and
# no parry comes out either: pressed on the tick after the fire, G + 1, the press waits through
# the cable's flight and into the pull, and is gone on G + 11. Without this, the light pressed in
# the 100 ms of the cable would still be swinging when the pull starts.
func test_with_the_cable_flying_no_attack_and_no_parry_comes_out_on_the_floor_either(
	command: StringName,
	_test_parameters := [[LIGHT], [CHARGED], [GUARD_BREAK], [PARRY]],
) -> void:
	var fighter := _fighter()
	var fire := _fire_alone(fighter)
	assert_int(fighter.state().mode).override_failure_message("not on the floor at the fire") \
			.is_equal(FighterState.Mode.GROUND)
	var press := fighter.tick()
	assert_int(press).is_equal(fire + 1)
	var violations: Array[String] = []
	for offset: int in BUFFER_TICKS + 1:
		var tick := fighter.tick()
		fighter.step(_press(command) if offset == 0 else MatrixRig.idle())
		var state := fighter.fought
		if state.action != FighterState.Action.NONE:
			violations.append("tick G + %d: %s" % [tick - fire, MatrixRig.line(state)])
		if state.buffered_command != command or state.buffered_tick != press:
			violations.append(
				"tick G + %d: slot (%s, %d)"
				% [tick - fire, state.buffered_command, state.buffered_tick]
			)
		var pulled := fighter.state().mode == FighterState.Mode.GRAPPLE
		if pulled != (tick >= fire + ATTACH_TICKS):
			violations.append(
				"tick G + %d: ends in %s" % [tick - fire, MatrixRig.mode_name(fighter.state().mode)]
			)
	fighter.step(MatrixRig.idle())
	_assert_no(violations)
	_assert_slot(fighter.fought, FighterCommand.NONE, FighterState.NEVER)
	assert_int(fighter.fought.stamina_spent_tick).override_failure_message("something was paid") \
			.is_equal(FighterState.NEVER)
	assert_bool(Combat.swinging(fighter.fought)).is_false()


# Criterion 4, the cable in the air: with the cable flying the guard does not rise on the floor,
# nor in the pull that follows.
func test_with_the_cable_flying_the_guard_does_not_rise_on_the_floor() -> void:
	var fighter := _fighter()
	_fire_alone(fighter)
	var violations: Array[String] = []
	for _tick: int in ATTACH_TICKS + 12:
		fighter.step(MatrixRig.hold_guard())
		if fighter.fought.action != FighterState.Action.NONE:
			violations.append("tick %d: %s" % [fighter.tick() - 1, MatrixRig.line(fighter.fought)])
	_assert_no(violations)


# Criterion 4, the cable in the air (limit): in the AIR mode with the flight's strike free, where
# the light would be the strike that descends, it does not come out with the cable flying either
# (combate.md, "Quando sai": "não sai com o cabo do gancho no ar"). Pressed on G + 1, it waits
# through the cable's flight and into the pull, is gone on G + 11, and spends no strike.
func test_with_the_cable_flying_the_strike_that_descends_does_not_come_out_in_the_air() -> void:
	var fighter := _fighter()
	fighter.rig.floor_on = false
	fighter.rig.airborne(IN_THE_AIR, Vector3.ZERO)
	MatrixRig.give_strike(fighter.state(), fighter.tick())
	var fire := _fire_alone(fighter)
	assert_int(fighter.state().mode).override_failure_message("not in the air at the fire") \
			.is_equal(FighterState.Mode.AIR)
	assert_bool(MatrixRig.strike_free(fighter.state())) \
			.override_failure_message("the flight has no strike to refuse") \
			.is_true()
	var press := fighter.tick()
	var violations: Array[String] = []
	for offset: int in BUFFER_TICKS + 1:
		var tick := fighter.tick()
		fighter.step(MatrixRig.press_light() if offset == 0 else MatrixRig.idle())
		var state := fighter.fought
		if state.action != FighterState.Action.NONE:
			violations.append("tick G + %d: %s" % [tick - fire, MatrixRig.line(state)])
		if state.buffered_command != LIGHT or state.buffered_tick != press:
			violations.append(
				"tick G + %d: slot (%s, %d)"
				% [tick - fire, state.buffered_command, state.buffered_tick]
			)
		var expected := FighterState.Mode.AIR
		if tick >= fire + ATTACH_TICKS:
			expected = FighterState.Mode.GRAPPLE
		if fighter.state().mode != expected:
			violations.append(
				"tick G + %d: ends in %s" % [tick - fire, MatrixRig.mode_name(fighter.state().mode)]
			)
	fighter.step(MatrixRig.idle())
	_assert_no(violations)
	_assert_slot(fighter.fought, FighterCommand.NONE, FighterState.NEVER)
	assert_int(fighter.fought.stamina_spent_tick).override_failure_message("something was paid") \
			.is_equal(FighterState.NEVER)
	assert_int(MatrixRig.air_light_tick(fighter.fought)).override_failure_message("a strike") \
			.is_equal(FighterState.NEVER)


# The control of the two tests above: standing on the floor with no cable out, the light pressed
# comes out on its tick and the guard held rises.
func test_on_the_floor_with_no_cable_the_light_comes_out_and_the_guard_rises() -> void:
	var fighter := _fighter()
	fighter.rest(2)
	var press := fighter.tick()
	fighter.step(MatrixRig.press_light())
	assert_int(fighter.fought.action).is_equal(FighterState.Action.WINDUP)
	assert_int(fighter.fought.action_since).is_equal(press)
	var guard := _fighter()
	guard.rest(2)
	guard.step(MatrixRig.hold_guard())
	assert_int(guard.fought.action).is_equal(FighterState.Action.BLOCK)

# --- Criterion 5: a hit on the wall ---


# The victim on its wall run takes `move` on C: the run of the scene to past the end of the stun.
# Returns the contact tick.
func _hit_on_the_wall(scene: Scene, move: StringName, offset: int, last_after: int) -> int:
	var entry := _victim_on_the_wall(scene)
	var contact := entry + 3 + offset
	_strike_on(scene, contact, move)
	scene.duel.run_through(contact + last_after)
	return contact


# Criterion 5: the light or the charged that touches whoever runs on the wall lands with no
# defense. The victim is in the hitstun from C + 1, frozen from C + 1 to C + h still on the wall;
# on C + 1 + h, the first tick its movement runs, the run ends as by the lost contact: the air
# since that tick, the velocity it had along the wall, gravity from then on, and the double jump
# as the entry left it; the same wall refuses it through the stun and after it; and it acts again
# on C + 24 + 4 or C + 42 + 7.
func test_a_hit_on_the_wall_ends_the_run_on_the_first_tick_the_movement_runs(
	move: StringName,
	contact_offset: int,
	damage: int,
	hitstun: int,
	hitstop: int,
	_test_parameters := [
		[LIGHT, LIGHT_CONTACT_OFFSET, LIGHT_DAMAGE, LIGHT_HITSTUN_TICKS, LIGHT_HITSTOP_TICKS],
		[
			CHARGED,
			CHARGED_CONTACT_OFFSET,
			CHARGED_DAMAGE,
			CHARGED_HITSTUN_TICKS,
			CHARGED_HITSTOP_TICKS,
		],
	],
) -> void:
	var scene := _scene(move)
	var free_after := hitstun + hitstop
	var contact := _hit_on_the_wall(scene, move, contact_offset, free_after + SPARE_TICKS)
	var fall := contact + 1 + hitstop
	var last := contact + free_after + SPARE_TICKS
	_assert_hit(scene, contact, damage, hitstop, last)
	# Frozen on the wall: the run still shows up to C + h.
	_assert_no(
		MatrixRig.mode_violations(scene.duel, VICTIM, contact, fall - 1, FighterState.Mode.WALL_RUN)
	)
	var on_the_wall := _row(scene, contact)
	var frozen_at := _row(scene, fall - 1).feet[VICTIM]
	assert_vector(frozen_at).override_failure_message("moved while frozen") \
			.is_equal_approx(on_the_wall.feet[VICTIM], Vector3.ONE * PLACE_HAIR)
	# The fall, on C + 1 + h, and for the rest of the run: the same wall refuses the body.
	var fell := _row(scene, fall)
	var ended := fell.ends[VICTIM]
	var message := "tick %d: the victim ends %s" % [fall, MatrixRig.matrix_line(ended)]
	assert_bool(fell.plans[VICTIM].frozen).override_failure_message(message).is_false()
	assert_int(fell.plans[VICTIM].state.mode).override_failure_message(message).is_equal(
		FighterState.Mode.AIR
	)
	assert_int(ended.mode).override_failure_message(message).is_equal(FighterState.Mode.AIR)
	assert_int(ended.mode_since).override_failure_message(message).is_equal(fall)
	assert_int(ended.jumps_used).override_failure_message(message).is_equal(
		on_the_wall.ends[VICTIM].jumps_used
	)
	_assert_no(MatrixRig.mode_violations(scene.duel, VICTIM, fall, last, FighterState.Mode.AIR))
	# The velocity it had along the wall, and gravity.
	var had := _horizontal(on_the_wall.velocities[VICTIM])
	assert_float(had.length()).is_equal_approx(WALL_RUN_SPEED_MPS, SPEED_HAIR)
	var keeps := "left the wall at %s, ran at %s" % [fell.velocities[VICTIM], had]
	assert_vector(_horizontal(fell.velocities[VICTIM])).override_failure_message(keeps) \
			.is_equal_approx(had, Vector3.ONE * SPEED_HAIR)
	var falling := _row(scene, fall + 1).velocities[VICTIM]
	assert_float(falling.y).override_failure_message("no gravity after the fall: %s" % falling) \
			.is_less(minf(0.0, fell.velocities[VICTIM].y))
	assert_vector(_horizontal(falling)).override_failure_message("the path changed in the stun") \
			.is_equal_approx(had, Vector3.ONE * SPEED_HAIR)
	_assert_acts_again_on(scene, contact + free_after)


# Limit: with a light that freezes nobody, the first tick the movement runs after the contact is
# C + 1, and the run ends there.
func test_with_no_hitstop_the_run_ends_on_the_tick_after_the_contact() -> void:
	var combat := MatrixRig.combat_with_hitstop(NO_HITSTOP_MS, NO_HITSTOP_MS, 60)
	var scene := _scene(LIGHT, combat)
	var contact := _hit_on_the_wall(scene, LIGHT, LIGHT_CONTACT_OFFSET, LIGHT_HITSTUN_TICKS)
	_assert_hit(scene, contact, LIGHT_DAMAGE, 0, contact + LIGHT_HITSTUN_TICKS)
	assert_int(_row(scene, contact).ends[VICTIM].mode).is_equal(FighterState.Mode.WALL_RUN)
	var ended := _row(scene, contact + 1).ends[VICTIM]
	assert_int(ended.mode).override_failure_message(MatrixRig.matrix_line(ended)).is_equal(
		FighterState.Mode.AIR
	)
	assert_int(ended.mode_since).is_equal(contact + 1)
	_assert_acts_again_on(scene, contact + LIGHT_HITSTUN_TICKS)


# The control: with no hit, the same run goes on past the tick the hit would have ended it.
func test_with_no_hit_the_wall_run_goes_on() -> void:
	var scene := _scene()
	var entry := _victim_on_the_wall(scene)
	var last := entry + 3 + LIGHT_CONTACT_OFFSET + LIGHT_HITSTUN_TICKS + SPARE_TICKS
	scene.duel.run_through(last)
	_assert_no(
		MatrixRig.mode_violations(scene.duel, VICTIM, entry, last, FighterState.Mode.WALL_RUN)
	)
	assert_int(_row(scene, last).ends[VICTIM].mode_since).is_equal(entry)


# Criteria 5 and 11: knocked off beside another collider, the body does not start another run in
# its stun. WALL_A ends and WALL_B begins in the same plane, between where the hit is taken and
# where the stun ends: without the rule, the body would start a run on WALL_B still stunned, with
# the double jump renewed. It stays in the air, the double jump as it was, until the stun ends;
# on that tick, the first with the hands free, still touching WALL_B at the run's speed, the run
# starts there.
func test_knocked_off_beside_another_collider_the_body_runs_only_when_the_stun_ends() -> void:
	var scene := _scene()
	var body := scene.duel.fighter(VICTIM).rig
	var first := body.add_wall(Vector3.RIGHT, body.position.x, WALL_A)
	first.along_max = SEAM_ALONG_M
	var second := body.add_wall(Vector3.RIGHT, body.position.x, WALL_B)
	second.along_min = SEAM_ALONG_M
	var entry := _victim_on_the_wall(scene)
	var contact := entry + 3 + LIGHT_CONTACT_OFFSET
	_strike_on(scene, contact)
	# The double jump spent, as after a return to the same wall (movimento.md, "Fins da corrida").
	scene.duel.fighter(VICTIM).state().jumps_used = 2
	var fall := contact + 1 + LIGHT_HITSTOP_TICKS
	var free := contact + LIGHT_HITSTUN_TICKS + LIGHT_HITSTOP_TICKS
	scene.duel.run_through(free + SPARE_TICKS)
	_assert_hit(scene, contact, LIGHT_DAMAGE, LIGHT_HITSTOP_TICKS, free + SPARE_TICKS)
	assert_str(String(_row(scene, contact).ends[VICTIM].wall_id)).is_equal(String(WALL_A))
	assert_float(second.along_of(_row(scene, contact).feet[VICTIM])) \
			.override_failure_message("the hit was taken past the seam") \
			.is_less(SEAM_ALONG_M)
	# In the stun the body passes the seam, beside WALL_B, and does not run on it.
	assert_float(second.along_of(_row(scene, free - 3).feet[VICTIM])) \
			.override_failure_message("the body never passed the seam in its stun") \
			.is_greater(SEAM_ALONG_M)
	_assert_no(MatrixRig.mode_violations(scene.duel, VICTIM, fall, free - 1, FighterState.Mode.AIR))
	var violations: Array[String] = []
	for tick: int in range(fall, free):
		if _row(scene, tick).ends[VICTIM].jumps_used != 2:
			violations.append("tick %d: the double jump was renewed" % tick)
	_assert_no(violations)
	# The hands are free on C + 28, and the run on WALL_B starts on that very tick.
	_assert_acts_again_on(scene, free)
	var started := _row(scene, free).ends[VICTIM]
	var message := "tick %d: %s, wall %s" % [free, MatrixRig.matrix_line(started), started.wall_id]
	assert_int(started.mode).override_failure_message(message).is_equal(FighterState.Mode.WALL_RUN)
	assert_int(started.mode_since).override_failure_message(message).is_equal(free)
	assert_str(String(started.wall_id)).override_failure_message(message).is_equal(String(WALL_B))
	assert_int(started.jumps_used).override_failure_message("another wall renews the double jump") \
			.is_equal(0)

# --- Criterion 5: a hit in the pull ---


# The victim fires the grapple from the floor and takes `move` in the pull, on C. Returns [fire,
# contact], the scene run to `last_after` ticks past the contact.
func _hit_in_the_pull(scene: Scene, move: StringName, offset: int, last_after: int) -> Array[int]:
	var fire := scene.duel.tick() + 2
	_victim_fires_on(scene, fire)
	var contact := fire + 2 + offset
	_strike_on(scene, contact, move)
	scene.duel.run_through(contact + last_after)
	return [fire, contact]


# Criterion 5: the light or the charged that touches whoever is pulled lands with no defense. The
# victim is in the hitstun from C + 1, frozen from C + 1 to C + h still on the cable; on
# C + 1 + h the grapple lets go as by the distance: no cable, the air since that tick, the
# velocity kept, the end stamped there, and that release is an impulse. The cooldown of 6 s
# counts from it: the grapple is ready again on C + 1 + h + 360 and not a tick before.
func test_a_hit_in_the_pull_releases_the_grapple_and_the_cooldown_counts_from_the_release(
	move: StringName,
	contact_offset: int,
	damage: int,
	hitstun: int,
	hitstop: int,
	_test_parameters := [
		[LIGHT, LIGHT_CONTACT_OFFSET, LIGHT_DAMAGE, LIGHT_HITSTUN_TICKS, LIGHT_HITSTOP_TICKS],
		[
			CHARGED,
			CHARGED_CONTACT_OFFSET,
			CHARGED_DAMAGE,
			CHARGED_HITSTUN_TICKS,
			CHARGED_HITSTOP_TICKS,
		],
	],
) -> void:
	var scene := _scene(move)
	var ticks := _hit_in_the_pull(scene, move, contact_offset, 1 + hitstop + COOLDOWN_TICKS + 2)
	var fire := ticks[0]
	var contact := ticks[1]
	var release := contact + 1 + hitstop
	var last := release + COOLDOWN_TICKS + 1
	assert_int(_row(scene, fire).ends[VICTIM].grapple_fired_tick) \
			.override_failure_message("the hook did not bite on %d" % fire) \
			.is_equal(fire)
	_assert_hit(scene, contact, damage, hitstop, last)
	# Frozen on the cable: the pull and the cable still show up to C + h.
	_assert_no(
		MatrixRig.mode_violations(
			scene.duel,
			VICTIM,
			fire + ATTACH_TICKS,
			release - 1,
			FighterState.Mode.GRAPPLE,
		),
	)
	var violations: Array[String] = []
	for tick: int in range(fire, release):
		var state := _row(scene, tick).ends[VICTIM]
		if state.grapple_fired_tick != fire:
			violations.append(
				"tick %d: the cable is gone, %s" % [tick, MatrixRig.matrix_line(state)]
			)
	for tick: int in range(release, last + 1):
		var state := _row(scene, tick).ends[VICTIM]
		if state.mode == FighterState.Mode.GRAPPLE:
			violations.append("tick %d: pulled again" % tick)
		if state.grapple_fired_tick != FighterState.NEVER or state.grapple_end_tick != release:
			violations.append("tick %d: %s" % [tick, MatrixRig.matrix_line(state)])
	_assert_no(violations)
	var pulled := _row(scene, contact)
	assert_float(pulled.velocities[VICTIM].length()).is_equal_approx(PULL_SPEED_MPS, SPEED_HAIR)
	var frozen_at := _row(scene, release - 1).feet[VICTIM]
	assert_vector(frozen_at).override_failure_message("moved while frozen") \
			.is_equal_approx(pulled.feet[VICTIM], Vector3.ONE * PLACE_HAIR)
	# The release, on C + 1 + h.
	var let_go := _row(scene, release)
	var ended := let_go.ends[VICTIM]
	var message := "tick %d: the victim ends %s" % [release, MatrixRig.matrix_line(ended)]
	assert_bool(let_go.plans[VICTIM].frozen).override_failure_message(message).is_false()
	assert_int(ended.mode).override_failure_message(message).is_equal(FighterState.Mode.AIR)
	assert_int(ended.mode_since).override_failure_message(message).is_equal(release)
	assert_int(ended.left_floor_tick).override_failure_message("the release opened a coyote") \
			.is_equal(FighterState.NEVER)
	assert_int(MatrixRig.impulse_tick(ended)).override_failure_message(message).is_equal(release)
	var kept := let_go.plans[VICTIM].velocity
	var keeps := "released at %s, was pulled at %s" % [kept, pulled.velocities[VICTIM]]
	assert_float(kept.distance_to(pulled.velocities[VICTIM])).override_failure_message(keeps) \
			.is_less(FREE_TICK_SLACK_MPS)
	assert_float(kept.length()).override_failure_message(keeps).is_greater(BLOCK_SPEED_MPS)
	_assert_acts_again_on(scene, contact + hitstun + hitstop)
	_assert_cooldown_from(scene, release)


# Criterion 5 and 8: the release by the hit taken is an impulse like any release: after the stun,
# still in the same flight, the light pressed is the strike that descends.
func test_after_the_release_by_a_hit_the_flight_has_a_strike() -> void:
	var scene := _scene()
	var fire := scene.duel.tick() + 2
	_victim_fires_on(scene, fire)
	var contact := fire + 2 + LIGHT_CONTACT_OFFSET
	var free := contact + LIGHT_HITSTUN_TICKS + LIGHT_HITSTOP_TICKS
	scene.victim.press(free, FighterCommand.LIGHT_ATTACK)
	_strike_on(scene, contact)
	scene.duel.run_through(contact)
	scene.duel.fighter(VICTIM).rig.floor_on = false
	scene.duel.run_through(free + SPARE_TICKS)
	assert_int(_row(scene, free - 1).ends[VICTIM].mode).is_equal(FighterState.Mode.AIR)
	_assert_acts_again_on(scene, free)
	assert_array(MatrixRig.fire_ticks(scene.duel, VICTIM, contact, AIR_LIGHT)).is_equal([free])


# The control: with no hit, the same pull goes on past the tick the hit would have released it,
# and lets go later, by the distance.
func test_with_no_hit_the_pull_goes_on_to_its_release_by_the_distance() -> void:
	var scene := _scene()
	var fire := scene.duel.tick() + 2
	_victim_fires_on(scene, fire)
	var would_release := fire + 2 + LIGHT_CONTACT_OFFSET + 1 + LIGHT_HITSTOP_TICKS
	scene.duel.run_through(would_release + 120)
	_assert_no(
		MatrixRig.mode_violations(
			scene.duel,
			VICTIM,
			fire + ATTACH_TICKS,
			would_release + SPARE_TICKS,
			FighterState.Mode.GRAPPLE,
		),
	)
	var end := scene.duel.fighter(VICTIM).state().grapple_end_tick
	assert_int(end).override_failure_message("the pull never let go").is_greater(
		would_release + SPARE_TICKS
	)

# --- Criterion 5: the cable still flying ---


# Criterion 5: a light that touches with the cable still flying, the victim standing on the floor,
# drops the cable on the first tick the movement runs from the tick it would attach,
# max(C + 5, G + 6): on G + 6 with the contact on the fire tick or the one after, on G + 9 with it
# on G + 4 (the attach tick, G + 6, is frozen), on G + 10 with it on G + 5. The cable shows until
# then, the pull never starts, and the cooldown counts from the drop: a hit always costs the
# grapple.
func test_a_hit_with_the_cable_still_flying_drops_it_when_it_would_attach(
	contact_after_the_fire: int,
	drop_after_the_fire: int,
	_test_parameters := [[0, 6], [1, 6], [4, 9], [5, 10]],
) -> void:
	assert_int(drop_after_the_fire).is_equal(
		maxi(contact_after_the_fire + 1 + LIGHT_HITSTOP_TICKS, ATTACH_TICKS)
	)
	var scene := _scene()
	var fire := FIRST_TICK + LIGHT_CONTACT_OFFSET + 3
	var contact := fire + contact_after_the_fire
	var drop := fire + drop_after_the_fire
	var last := drop + COOLDOWN_TICKS + 1
	_victim_fires_on(scene, fire)
	_strike_on(scene, contact)
	scene.duel.run_through(last)
	assert_int(_row(scene, fire).ends[VICTIM].grapple_fired_tick) \
			.override_failure_message("the hook did not bite on %d" % fire) \
			.is_equal(fire)
	_assert_hit(scene, contact, LIGHT_DAMAGE, LIGHT_HITSTOP_TICKS, last)
	var violations: Array[String] = []
	for row: Duel.Row in scene.duel.rows:
		var state := row.ends[VICTIM]
		if state.mode == FighterState.Mode.GRAPPLE:
			violations.append("tick %d: the pull started" % row.tick)
		if row.tick >= fire and row.tick < drop and state.grapple_fired_tick != fire:
			violations.append(
				"tick %d: the cable is gone, %s" % [row.tick, MatrixRig.matrix_line(state)]
			)
		if row.tick >= drop:
			if state.grapple_fired_tick != FighterState.NEVER or state.grapple_end_tick != drop:
				violations.append("tick %d: %s" % [row.tick, MatrixRig.matrix_line(state)])
	_assert_no(violations)
	_assert_cooldown_from(scene, drop)


# The control: with no hit, the same cable attaches on G + 6 and the pull starts.
func test_with_no_hit_the_cable_attaches_and_the_pull_starts() -> void:
	var scene := _scene()
	var fire := FIRST_TICK + LIGHT_CONTACT_OFFSET + 3
	_victim_fires_on(scene, fire)
	scene.duel.run_through(fire + ATTACH_TICKS + 2)
	assert_int(_row(scene, fire + ATTACH_TICKS - 1).ends[VICTIM].mode).is_equal(
		FighterState.Mode.GROUND
	)
	assert_int(_row(scene, fire + ATTACH_TICKS).ends[VICTIM].mode).is_equal(
		FighterState.Mode.GRAPPLE
	)


# Criterion 5, the grab: the guard break grabs the victim standing with its cable still flying,
# fired on G, the hand touching on C, from G to G + 5. The victim stays GRABBED where it stands,
# never pulled, and the cable is dropped on max(C + 5, G + 6), the end stamped there: on C + 6
# with the fire on the contact tick, on C + 5 with it one or five ticks before.
func test_a_grab_with_the_cable_still_flying_drops_it_and_the_victim_stays_held(
	fire_before_the_contact: int,
	drop_after_the_contact: int,
	_test_parameters := [[0, 6], [1, 5], [5, 5]],
) -> void:
	assert_int(drop_after_the_contact).is_equal(
		maxi(1 + GRAB_HITSTOP_TICKS, ATTACH_TICKS - fire_before_the_contact)
	)
	# The victim's camera looks down -Z, where its point is, as a player would aim it; the hand
	# grabs from any side (combate.md, "Quem a quebra agarra").
	var scene := _scene(GUARD_BREAK, null, WITHIN_THE_HAND, LOOKING_AWAY)
	var contact := FIRST_TICK + HAND_CONTACT_OFFSET + 8
	var fire := contact - fire_before_the_contact
	var drop := contact + drop_after_the_contact
	var last := contact + HELD_UNTIL
	_victim_fires_on(scene, fire)
	scene.attacker.press(contact - HAND_CONTACT_OFFSET, GUARD_BREAK)
	scene.duel.run_through(last)
	assert_int(scene.duel.contact_tick_of(ATTACKER)).is_equal(contact)
	assert_int(_row(scene, fire).ends[VICTIM].grapple_fired_tick) \
			.override_failure_message("the hook did not bite on %d" % fire) \
			.is_equal(fire)
	var held := _row(scene, contact + 1).fought[VICTIM]
	assert_bool(MatrixRig.is_grabbed(held)).override_failure_message(MatrixRig.line(held)).is_true()
	assert_int(MatrixRig.grabbed_tick(held)).is_equal(contact)
	_assert_no(
		MatrixRig.action_violations(scene.duel, VICTIM, contact + 1, last, MatrixRig.grabbed())
	)
	var stood := _row(scene, contact).feet[VICTIM]
	var violations: Array[String] = []
	for row: Duel.Row in scene.duel.rows:
		var state := row.ends[VICTIM]
		if state.mode == FighterState.Mode.GRAPPLE:
			violations.append("tick %d: the pull started" % row.tick)
		if row.tick > contact and row.feet[VICTIM].distance_to(stood) > PLACE_HAIR:
			violations.append("tick %d: the held body moved to %s" % [row.tick, row.feet[VICTIM]])
		if row.tick >= fire and row.tick < drop and state.grapple_fired_tick != fire:
			violations.append(
				"tick %d: the cable is gone, %s" % [row.tick, MatrixRig.matrix_line(state)]
			)
		if row.tick >= drop:
			if state.grapple_fired_tick != FighterState.NEVER or state.grapple_end_tick != drop:
				violations.append("tick %d: %s" % [row.tick, MatrixRig.matrix_line(state)])
	_assert_no(violations)
