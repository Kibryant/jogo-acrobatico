# Criterion 3 of TASK-12.5: in the air nobody defends (glossario.md, "No ar"; combate.md, "A matriz
# de posição" and "A matriz no tick": "No ar ninguém se defende"; DEC-0050; DEC-0061), through the
# public interface of core/fighter, with MatrixRigs under a Duel and a TickPhoto taken on every
# tick. Whoever defends resolves the contact by its own state at the end of the contact tick C
# (DEC-0055 §3): with the mode in the air, the block and the parry are worth nothing, and the
# move lands with its stun and its hitstop from C. That holds for the guard of the very tick the
# body left the floor, and for the blockstun and the parry stance carried off a ledge. The armor
# of the charged stays, because it is the move's and not a defense; the dash that leaves a ledge
# is still the dash, invulnerable from its 3rd to its 10th tick; the guard break grabs nobody in
# the air; and the body hit in the air follows its path, with no input and with gravity. Each
# case has its control on the floor. Every number comes from docs/design, cited by section; ticks
# by hand from the ms, nearest tick with ties up.
extends GdUnitTestSuite

const MatrixRig := preload("res://test/core/fighter/matrix_rig.gd")
const Player := preload("res://test/core/fighter/grab_player.gd")
const MovementRig := preload("res://test/core/fighter/movement_rig.gd")
const Duel := preload("res://test/core/fighter/duel.gd")

const FIRST_TICK := 1000 # any tick: the rules read stamps, not counts (visao-geral.md)
const LIGHT := &"light_attack" # glossario.md, "Golpe leve"
const CHARGED := &"charged_attack" # glossario.md, "Golpe carregado"
const GUARD_BREAK := MatrixRig.GUARD_BREAK
# The defender first by name: a slice that touches two fighters gives the swing's one contact to
# the first by name (combate.md, "O leve no tick": "Os alvos são testados em ordem de nome").
const DEFENDER_NAME := &"A"
const ATTACKER_NAME := &"B"
const SECOND_NAME := &"C"
const DEFENDER := 0
const ATTACKER := 1
const SECOND := 2

# combate.md, "Os golpes e as defesas": the light is 15 / 6 / 12 ticks at 60 and takes 12; the
# charged is 42 / 7 / 27 and takes 30; the guard break is 21 / 6 / 24, 51 in all.
const LIGHT_WINDUP_TICKS := 15
const LIGHT_SWING_TICKS := 33
const LIGHT_DAMAGE := 12
const CHARGED_WINDUP_TICKS := 42
const CHARGED_DAMAGE := 30
const BREAK_WINDUP_TICKS := 21
const BREAK_SWING_TICKS := 51
# combate.md, "O tranco e a vantagem": "Leve acerta: 400 ms, 24 ticks"; "Leve bloqueado: 250 ms,
# 15 ticks"; "Carregado acerta: 700 ms, 42 ticks". "O hitstop e o tremor": "Leve acerta: 67 ms, 4
# ticks"; "Leve bloqueado: 33 ms, 2 ticks"; "Carregado acerta: 117 ms, 7 ticks".
const LIGHT_HITSTUN_MS := 400
const LIGHT_HITSTUN_TICKS := 24
const LIGHT_HITSTOP_MS := 67
const LIGHT_HITSTOP_TICKS := 4
const LIGHT_BLOCK_HITSTOP_MS := 33
const LIGHT_BLOCK_HITSTOP_TICKS := 2
const CHARGED_HITSTOP_MS := 117
const CHARGED_HITSTOP_TICKS := 7
# combate.md, "O bloqueio, a guarda andando e a stamina": the guard rises in 100 ms, 6 ticks; 5 of
# stamina per light blocked.
const GUARD_RAISE_TICKS := 6
const BLOCK_COST := 5.0
const STAMINA_MAX := 100.0 # movimento.md, "Stamina": "Máximo"
const MAX_HEALTH := 100 # partida.md, "A vida sem partida"
# movimento.md, "Dash": 4 m in 200 ms, 12 ticks, a third of a metre per tick; "Invulnerabilidade:
# dos ticks 3 a 10 dos 12".
const DASH_TICKS := 12
const DASH_STEP_M := 4.0 / 12.0
const FIRST_INVULNERABLE_TICK := 3
# movimento.md, "Pulo e ar": "Controle no ar: 0,194 m/s por tick a 60".
const AIR_ACCEL_PER_TICK_AT_60 := 0.194

# The attacker stands at the origin and swings down -Z. A defender 2,0 m dead ahead sits under the
# blade's tip at theta 0: the light touches on its third active tick, 17 ticks after the press
# (test/core/fighter/combat_block_test.gd). One 0,5 m ahead has the blade inside its body on every
# active tick: the contact is the first active tick, 15 after the press. One 1,5 m ahead is
# touched by the charged's cut on its first active tick, 42 after the press (combate.md, "O toque
# do carregado").
const FACING := Vector3(0.0, 0.0, -2.0)
const LIGHT_CONTACT_OFFSET := 17
const PARKED := Vector3(0.0, 0.0, -0.5)
const PARKED_CONTACT_OFFSET := 15
const CLOSE := Vector3(0.0, 0.0, -1.5)
# A second attacker 1,5 m behind the first, 2,0 m from the parked defender, looking down -Z too
# (combat_block_test.gd): its third slice reaches the defender 17 ticks after its press.
const SECOND_FEET := Vector3(0.0, 0.0, 1.5)
# The hand of the guard break, straight along -Z, first touches a body 1,05 m away with its 4th
# slice, 21 + 3 ticks after the press (test/core/fighter/combat_grab_test.gd).
const WITHIN_THE_HAND := Vector3(0.0, 0.0, -1.05)
const HAND_CONTACT_OFFSET := 24
# The light against the dash (test/core/fighter/combat_dodge_test.gd): the dasher comes straight
# at the attacker along -Z; the photo of the third active tick shows it 2,3 m away, on the tick 3
# of its dash, and the photo of the fourth 1,967 m away, on the tick 4: both within the slices.
const SEEN_AT_M := 2.3
const THIRD_SLICE := 3
# Looking back at the attacker, +Z, the yaw pi; looking away from it, yaw 0.
const FACING_THE_ATTACKER := PI
const LOOKING_AWAY := 0.0
const FAR := Vector3(50.0, 0.0, 0.0) # a fighter whose body is elsewhere
# A body in the air by hand, 10 m up, moving 5 m/s along +X: arithmetic, not design numbers.
const FLYING_AT := Vector3(50.0, 10.0, 0.0)
const FLYING := Vector3(5.0, 0.0, 0.0)
const AGAINST_THE_FLIGHT := Vector2(-1, 0) # with the camera on yaw 0, the stick's left is -X
const FORWARD := Vector2(0, 1) # move.y goes forward, relative to yaw (TASK-9 plan)
const HAIR := 1e-6 # floating-point slack, not a design number
const SPEED_HAIR := 1e-4 # velocities are single-precision vectors
const PLACE_HAIR := 1e-3 # a millimetre on a position summed over ticks in 32-bit vectors
const SPARE_TICKS := 6 # ticks a run keeps going past the last event: arithmetic
const PRESS_AFTER_START := 12 # ticks after FIRST_TICK the attacker presses: arithmetic
const PRESS := FIRST_TICK + PRESS_AFTER_START


# The fighters of one scene and their scripts.
class Scene:
	var duel := Duel.new()
	var defender: Player
	var attacker: Player
	var second: Player


func _rig(name: StringName, feet: Vector3, yaw: float) -> MatrixRig:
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


# The defender at defender_feet with its camera on defender_yaw, index 0, and the attacker at the
# origin, its `move` going down -Z, pressing it on PRESS, index 1.
func _scene(defender_feet: Vector3, defender_yaw: float, move := LIGHT) -> Scene:
	var scene := Scene.new()
	scene.defender = Player.new(defender_yaw)
	scene.attacker = Player.new(_camera_for(0.0, move))
	scene.attacker.press(PRESS, move)
	scene.duel.add(_rig(DEFENDER_NAME, defender_feet, defender_yaw), scene.defender.input)
	scene.duel.add(_rig(ATTACKER_NAME, Vector3.ZERO, 0.0), scene.attacker.input)
	return scene


func _assert_no(violations: Array[String]) -> void:
	assert_array(violations).override_failure_message(MatrixRig.brief(violations)).is_empty()


func _fought(scene: Scene, tick: int, index: int) -> FighterState:
	var row := scene.duel.row_at(tick)
	assert_object(row).override_failure_message("tick %d was not run" % tick).is_not_null()
	if row == null:
		return FighterState.new()
	return row.fought[index]


func _end(scene: Scene, tick: int, index: int) -> FighterState:
	var row := scene.duel.row_at(tick)
	assert_object(row).override_failure_message("tick %d was not run" % tick).is_not_null()
	if row == null:
		return FighterState.new()
	return row.ends[index]


# The attacker `index` stamped its one contact on `contact`, on the defender.
func _assert_contact(scene: Scene, contact: int, index := ATTACKER) -> void:
	var stamped := scene.duel.contact_tick_of(index)
	var message := "contact at %d, expected %d" % [stamped, contact]
	assert_int(stamped).override_failure_message(message).is_equal(contact)
	assert_str(String(_fought(scene, contact, index).contact_target)).is_equal(
		String(DEFENDER_NAME)
	)


# The defender left the floor: its end state of `tick` is in the air.
func _assert_in_the_air(scene: Scene, tick: int) -> void:
	var state := _end(scene, tick, DEFENDER)
	var message := "tick %d: the defender ends in %s, expected AIR" % [
		tick,
		MatrixRig.mode_name(state.mode),
	]
	assert_int(state.mode).override_failure_message(message).is_equal(FighterState.Mode.AIR)
	assert_int(MatrixRig.is_airborne(state.mode)) \
			.override_failure_message("Movement.is_airborne does not say AIR is in the air") \
			.is_equal(MatrixRig.YES)


# The defender took the contact at `contact` as with no defense: on contact + 1 it is in the
# hitstun since the contact, with the damage, the hurt stamp, no new block and no parry stamp, and
# frozen for the hitstop of a hit, from contact + 1 to contact + hitstop, and on no other tick up
# to `last`.
func _assert_hit(scene: Scene, contact: int, damage: int, hitstop: int, last: int) -> void:
	var before := _fought(scene, contact, DEFENDER)
	var state := _fought(scene, contact + 1, DEFENDER)
	var message := "tick %d: the defender is %s, expected the hit of the contact at %d" % [
		contact + 1,
		MatrixRig.matrix_line(state),
		contact,
	]
	assert_int(state.action).override_failure_message(message).is_equal(FighterState.Action.HITSTUN)
	assert_int(state.hurt_tick).override_failure_message(message).is_equal(contact)
	assert_int(state.health).override_failure_message(message).is_equal(before.health - damage)
	assert_int(state.block_tick).override_failure_message(message).is_equal(before.block_tick)
	assert_int(state.parry_tick).override_failure_message(message).is_equal(before.parry_tick)
	assert_int(state.stamina_spent_tick).override_failure_message("the defender paid a block") \
			.is_equal(before.stamina_spent_tick)
	_assert_no(
		MatrixRig.frozen_violations(scene.duel, DEFENDER, contact + 1, contact + hitstop, last)
	)


# The conversion: the ms of the stuns and of the hitstops are these ticks at 60.
func test_the_ms_of_the_stuns_and_the_hitstops_are_these_ticks_at_60() -> void:
	assert_int(Ticks.from_ms(LIGHT_HITSTUN_MS, 60)).is_equal(LIGHT_HITSTUN_TICKS)
	assert_int(Ticks.from_ms(LIGHT_HITSTOP_MS, 60)).is_equal(LIGHT_HITSTOP_TICKS)
	assert_int(Ticks.from_ms(LIGHT_BLOCK_HITSTOP_MS, 60)).is_equal(LIGHT_BLOCK_HITSTOP_TICKS)
	assert_int(Ticks.from_ms(CHARGED_HITSTOP_MS, 60)).is_equal(CHARGED_HITSTOP_TICKS)


# Criterion 3, the guard: the guard is up, complete, on the contact tick C, and on that very tick
# the body leaves the floor, off a ledge or by a jump. The defender ends C in the air, so the
# block is worth nothing: the light lands for 12, with the hitstun and the 4 ticks of a hit, and
# no block is stamped or paid.
func test_the_guard_of_the_tick_the_body_left_the_floor_blocks_nothing(
	by_a_jump: bool,
	_test_parameters := [[false], [true]],
) -> void:
	var contact := PRESS + LIGHT_CONTACT_OFFSET
	var last := contact + LIGHT_HITSTUN_TICKS + LIGHT_HITSTOP_TICKS + SPARE_TICKS
	var scene := _scene(FACING, FACING_THE_ATTACKER)
	scene.defender.guard_from(FIRST_TICK, true)
	if by_a_jump:
		scene.defender.press(contact, FighterCommand.JUMP)
	scene.duel.run_through(contact - 1)
	if not by_a_jump:
		scene.duel.fighter(DEFENDER).rig.floor_on = false
	scene.duel.run_through(last)
	_assert_contact(scene, contact)
	var guard := _fought(scene, contact - 1, DEFENDER)
	assert_int(guard.action).override_failure_message("the guard was not up before the contact") \
			.is_equal(FighterState.Action.BLOCK)
	assert_int(guard.action_since).is_less_equal(contact - GUARD_RAISE_TICKS)
	if not by_a_jump:
		assert_int(_fought(scene, contact, DEFENDER).action) \
				.override_failure_message("the guard was not up on the contact tick") \
				.is_equal(FighterState.Action.BLOCK)
	_assert_in_the_air(scene, contact)
	_assert_hit(scene, contact, LIGHT_DAMAGE, LIGHT_HITSTOP_TICKS, last)
	assert_float(Stamina.at(_fought(scene, contact + 1, DEFENDER), _config(), contact + 1)) \
			.is_equal_approx(STAMINA_MAX, HAIR)


func _config() -> MovementConfig:
	return MovementRig.load_config(60)


# The control: on the floor the same guard blocks the same light: no damage, the block's stamp, 5
# paid and the 2 ticks of a block.
func test_on_the_floor_the_same_guard_blocks() -> void:
	var contact := PRESS + LIGHT_CONTACT_OFFSET
	var last := contact + LIGHT_HITSTUN_TICKS + SPARE_TICKS
	var scene := _scene(FACING, FACING_THE_ATTACKER)
	scene.defender.guard_from(FIRST_TICK, true)
	scene.duel.run_through(last)
	_assert_contact(scene, contact)
	var state := _fought(scene, contact + 1, DEFENDER)
	assert_int(state.action).override_failure_message(MatrixRig.matrix_line(state)).is_equal(
		FighterState.Action.BLOCKSTUN
	)
	assert_int(state.block_tick).is_equal(contact)
	assert_int(state.health).is_equal(MAX_HEALTH)
	assert_float(Stamina.at(state, _config(), contact + 1)).is_equal_approx(
		STAMINA_MAX - BLOCK_COST,
		HAIR,
	)
	_assert_no(
		MatrixRig.frozen_violations(
			scene.duel,
			DEFENDER,
			contact + 1,
			contact + LIGHT_BLOCK_HITSTOP_TICKS,
			last,
		),
	)


# The first light is blocked on the floor at C1, and a second attacker's light touches at
# C1 + 5, inside the blockstun, with the guard still held. Returns the scene, run to `last`; with
# `off_a_ledge` the floor ends under the defender right after the first contact.
func _two_lights_on_a_guard(off_a_ledge: bool, last: int) -> Scene:
	var first_contact := PRESS + PARKED_CONTACT_OFFSET
	var second_contact := first_contact + LIGHT_BLOCK_HITSTOP_TICKS + 3
	var scene := _scene(PARKED, FACING_THE_ATTACKER)
	scene.defender.guard_from(FIRST_TICK, true)
	scene.second = Player.new(_camera_for(0.0, LIGHT))
	scene.second.press(second_contact - LIGHT_CONTACT_OFFSET, LIGHT)
	scene.duel.add(_rig(SECOND_NAME, SECOND_FEET, 0.0), scene.second.input)
	scene.duel.run_through(first_contact)
	if off_a_ledge:
		scene.duel.fighter(DEFENDER).rig.floor_on = false
	scene.duel.run_through(last)
	return scene


# Criterion 3, the blockstun carried off a ledge: the defender blocks a light on the floor, the
# floor ends under it, and a second light touches inside the blockstun, the guard still held. In
# the air the blockstun blocks nothing: the second light lands for 12 with its hitstun.
func test_the_blockstun_carried_off_a_ledge_blocks_nothing() -> void:
	var first_contact := PRESS + PARKED_CONTACT_OFFSET
	var second_contact := first_contact + LIGHT_BLOCK_HITSTOP_TICKS + 3
	var last := second_contact + LIGHT_HITSTUN_TICKS + LIGHT_HITSTOP_TICKS + SPARE_TICKS
	var scene := _two_lights_on_a_guard(true, last)
	assert_int(_fought(scene, first_contact + 1, DEFENDER).block_tick) \
			.override_failure_message("the first light was not blocked") \
			.is_equal(first_contact)
	_assert_contact(scene, second_contact, SECOND)
	var carried := _fought(scene, second_contact, DEFENDER)
	assert_int(carried.action).override_failure_message("not in the blockstun on the contact") \
			.is_equal(FighterState.Action.BLOCKSTUN)
	_assert_in_the_air(scene, second_contact)
	var state := _fought(scene, second_contact + 1, DEFENDER)
	var message := "tick %d: %s" % [second_contact + 1, MatrixRig.matrix_line(state)]
	assert_int(state.action).override_failure_message(message).is_equal(FighterState.Action.HITSTUN)
	assert_int(state.hurt_tick).override_failure_message(message).is_equal(second_contact)
	assert_int(state.health).override_failure_message(message).is_equal(MAX_HEALTH - LIGHT_DAMAGE)
	assert_int(state.block_tick).override_failure_message(message).is_equal(first_contact)
	assert_float(Stamina.at(state, _config(), second_contact + 1)) \
			.override_failure_message("a second block was paid") \
			.is_equal_approx(STAMINA_MAX - BLOCK_COST, HAIR)
	assert_int(state.frozen_until_tick).override_failure_message(message).is_equal(
		second_contact + LIGHT_HITSTOP_TICKS
	)


# The control: on the floor the blockstun counts as the guard up, and the second light is blocked
# too (combat_block_test.gd).
func test_on_the_floor_the_blockstun_blocks_the_second_light() -> void:
	var first_contact := PRESS + PARKED_CONTACT_OFFSET
	var second_contact := first_contact + LIGHT_BLOCK_HITSTOP_TICKS + 3
	var last := second_contact + LIGHT_HITSTUN_TICKS + SPARE_TICKS
	var scene := _two_lights_on_a_guard(false, last)
	_assert_contact(scene, second_contact, SECOND)
	var state := _fought(scene, second_contact + 1, DEFENDER)
	assert_int(state.block_tick).override_failure_message(MatrixRig.matrix_line(state)).is_equal(
		second_contact
	)
	assert_int(state.health).is_equal(MAX_HEALTH)


# The defender presses the parry 3 ticks before the charged's contact, inside the window. Returns
# the scene, run to `last`; with `off_a_ledge` the floor ends under the defender one tick before
# the contact, so it ends the contact tick in the air, still in the stance.
func _a_parry_in_the_window(off_a_ledge: bool, last: int) -> Scene:
	var contact := PRESS + CHARGED_WINDUP_TICKS
	var scene := _scene(CLOSE, FACING_THE_ATTACKER, CHARGED)
	scene.defender.press(contact - 3, FighterCommand.PARRY)
	scene.duel.run_through(contact - 2)
	if off_a_ledge:
		scene.duel.fighter(DEFENDER).rig.floor_on = false
	scene.duel.run_through(last)
	return scene


# Criterion 3, the parry: the stance is up and the charged touches inside its window, but the body
# left the floor: the parry is worth nothing. The charged lands for 30, with its hitstun and its 7
# ticks, and the attacker is never parried.
func test_the_parry_stance_carried_off_a_ledge_parries_nothing() -> void:
	var contact := PRESS + CHARGED_WINDUP_TICKS
	var last := contact + CHARGED_HITSTOP_TICKS + SPARE_TICKS
	var scene := _a_parry_in_the_window(true, last)
	_assert_contact(scene, contact)
	var stance := _fought(scene, contact, DEFENDER)
	assert_int(stance.action).override_failure_message("not in the stance on the contact tick") \
			.is_equal(FighterState.Action.PARRY)
	assert_int(stance.action_since).is_equal(contact - 3)
	_assert_in_the_air(scene, contact)
	_assert_hit(scene, contact, CHARGED_DAMAGE, CHARGED_HITSTOP_TICKS, last)
	var violations: Array[String] = []
	for row: Duel.Row in scene.duel.rows:
		var attacker := row.fought[ATTACKER]
		if attacker.action == FighterState.Action.PARRIED:
			violations.append("tick %d: the attacker is PARRIED" % row.tick)
		if attacker.parried_tick != FighterState.NEVER:
			violations.append("tick %d: the attacker has a parried stamp" % row.tick)
	_assert_no(violations)
	_assert_no(
		MatrixRig.frozen_violations(
			scene.duel,
			ATTACKER,
			contact + 2,
			contact + 1 + CHARGED_HITSTOP_TICKS,
			last,
		),
	)


# The control: on the floor the same parry parries the same charged.
func test_on_the_floor_the_same_parry_parries() -> void:
	var contact := PRESS + CHARGED_WINDUP_TICKS
	var last := contact + CHARGED_HITSTOP_TICKS + SPARE_TICKS
	var scene := _a_parry_in_the_window(false, last)
	_assert_contact(scene, contact)
	var state := _fought(scene, contact + 1, DEFENDER)
	assert_int(state.parry_tick).override_failure_message(MatrixRig.matrix_line(state)).is_equal(
		contact
	)
	assert_int(state.health).is_equal(MAX_HEALTH)
	assert_int(_fought(scene, contact + 2, ATTACKER).action).is_equal(FighterState.Action.PARRIED)


# Criterion 3, the armor stays: the windup of the charged carried off a ledge keeps its armor
# against the light, because the armor is the move's and not a defense. The light takes its 12
# and stamps the hit, but there is no stun and no freeze: the windup goes on, in the air, and the
# attacker freezes the 4 ticks of a hit.
func test_the_charged_windup_carried_off_a_ledge_keeps_its_armor(
	off_a_ledge: bool,
	_test_parameters := [[true], [false]],
) -> void:
	var contact := PRESS + LIGHT_CONTACT_OFFSET
	var charge := contact - 10
	var last := contact + LIGHT_HITSTOP_TICKS + SPARE_TICKS
	var scene := _scene(FACING, LOOKING_AWAY)
	scene.defender.press(charge, FighterCommand.CHARGED_ATTACK)
	scene.duel.run_through(contact - 3)
	if off_a_ledge:
		scene.duel.fighter(DEFENDER).rig.floor_on = false
	scene.duel.run_through(last)
	_assert_contact(scene, contact)
	if off_a_ledge:
		_assert_in_the_air(scene, contact)
	var state := _fought(scene, contact + 1, DEFENDER)
	var message := "tick %d: %s" % [contact + 1, MatrixRig.matrix_line(state)]
	assert_int(state.health).override_failure_message(message).is_equal(MAX_HEALTH - LIGHT_DAMAGE)
	assert_int(state.hurt_tick).override_failure_message(message).is_equal(contact)
	assert_int(state.action).override_failure_message(message).is_equal(FighterState.Action.WINDUP)
	assert_int(state.action_since).override_failure_message(message).is_equal(charge)
	assert_str(String(state.action_move)).override_failure_message(message).is_equal(
		String(CHARGED)
	)
	assert_bool(Combat.stunned(state)).override_failure_message(message).is_false()
	_assert_no(
		MatrixRig.frozen_violations(
			scene.duel,
			DEFENDER,
			FighterState.NEVER,
			FighterState.NEVER,
			last,
		),
	)
	_assert_no(
		MatrixRig.frozen_violations(
			scene.duel,
			ATTACKER,
			contact + 2,
			contact + 1 + LIGHT_HITSTOP_TICKS,
			last,
		),
	)


# Criterion 3, the dash that leaves a ledge is still the dash: the floor ends under the dasher on
# the second tick of its dash, and the blade that passes over it on its ticks 3 and 4 stamps no
# contact (combate.md, the row "Dash" of the matrix; movimento.md, "Saindo da beirada").
func test_the_dash_that_leaves_a_ledge_is_still_invulnerable_from_its_3rd_tick() -> void:
	var third := PRESS + LIGHT_WINDUP_TICKS + THIRD_SLICE - 1
	var dash := third - FIRST_INVULNERABLE_TICK + 1
	var start := Vector3(0.0, 0.0, -(SEEN_AT_M + DASH_STEP_M * (FIRST_INVULNERABLE_TICK - 1)))
	var scene := _scene(start, FACING_THE_ATTACKER)
	scene.defender.press(dash, FighterCommand.DASH)
	scene.defender.push_from(dash, FORWARD)
	scene.defender.push_from(dash + 1, Vector2.ZERO)
	scene.duel.run_through(dash)
	scene.duel.fighter(DEFENDER).rig.floor_on = false
	scene.duel.run_through(PRESS + LIGHT_SWING_TICKS + SPARE_TICKS)
	var violations: Array[String] = []
	for seen: int in [third, third + 1]:
		var shown := scene.duel.row_at(seen - 1)
		var state := shown.ends[DEFENDER]
		if state.mode != FighterState.Mode.DASH or state.dash_tick != dash:
			violations.append("tick %d: not in the dash, %s" % [seen, MatrixRig.matrix_line(state)])
		if state.on_floor:
			violations.append("tick %d: the dasher is still on the floor" % seen)
		var away := Vector2(shown.feet[DEFENDER].x, shown.feet[DEFENDER].z).length()
		var expected := SEEN_AT_M - DASH_STEP_M * (seen - third)
		if absf(away - expected) > PLACE_HAIR:
			violations.append("tick %d: seen %.3f m away, expected %.3f" % [seen, away, expected])
	_assert_no(violations)
	assert_int(scene.duel.contact_tick_of(ATTACKER)) \
			.override_failure_message("the blade stamped a contact on the dash off the ledge") \
			.is_equal(FighterState.NEVER)
	var dasher := scene.duel.rows[scene.duel.rows.size() - 1].ends[DEFENDER]
	assert_int(dasher.health).is_equal(MAX_HEALTH)
	assert_int(dasher.hurt_tick).is_equal(FighterState.NEVER)
	assert_int(MatrixRig.free_tick(scene.duel, ATTACKER, PRESS + 1)).is_equal(
		PRESS + LIGHT_SWING_TICKS
	)


# Criterion 3, the guard break: the floor ends under the target on the very tick the hand touches
# it, so its own state at the end of the contact tick is the air: the hand grabs nobody, and the
# guard break recovers on its own, free 51 ticks after its press. On the floor, the same hand
# grabs.
func test_the_guard_break_grabs_nobody_in_the_air(
	off_a_ledge: bool,
	_test_parameters := [[true], [false]],
) -> void:
	var contact := PRESS + HAND_CONTACT_OFFSET
	var scene := _scene(WITHIN_THE_HAND, FACING_THE_ATTACKER, GUARD_BREAK)
	scene.duel.run_through(contact - 1)
	if off_a_ledge:
		scene.duel.fighter(DEFENDER).rig.floor_on = false
	scene.duel.run_through(PRESS + BREAK_SWING_TICKS + SPARE_TICKS)
	_assert_contact(scene, contact)
	var after := _fought(scene, contact + 1, DEFENDER)
	if not off_a_ledge:
		assert_bool(MatrixRig.is_grabbed(after)).override_failure_message(MatrixRig.line(after)) \
				.is_true()
		assert_int(MatrixRig.grabbed_tick(after)).is_equal(contact)
		return
	_assert_in_the_air(scene, contact)
	var violations: Array[String] = []
	for row: Duel.Row in scene.duel.rows:
		var target := row.fought[DEFENDER]
		if MatrixRig.is_grabbed(target) or MatrixRig.grabbed_tick(target) != FighterState.NEVER:
			violations.append("tick %d: the target is %s" % [row.tick, MatrixRig.line(target)])
		if MatrixRig.is_grabbing(row.fought[ATTACKER]):
			violations.append("tick %d: the grabber is GRABBING" % row.tick)
		if row.plans[ATTACKER].frozen or row.plans[DEFENDER].frozen:
			violations.append("tick %d: somebody froze" % row.tick)
	_assert_no(violations)
	assert_int(MatrixRig.free_tick(scene.duel, ATTACKER, PRESS + 1)).is_equal(
		PRESS + BREAK_SWING_TICKS
	)


# Criterion 3, the body: hit in the air, the body freezes where it is for the hitstop and then
# follows its path through the hitstun: no input moves it, so the push against its flight, which
# braked it before the hit, changes nothing in the stun, and gravity goes on; once the stun is
# over the push brakes it again. The body is far away; the photo of the attacker's third active
# tick shows it under the blade's tip (DEC-0051 §1).
func test_hit_in_the_air_the_body_follows_its_path_without_input_and_with_gravity() -> void:
	var contact := PRESS + LIGHT_CONTACT_OFFSET
	var thaw := contact + 1 + LIGHT_HITSTOP_TICKS
	var free := contact + LIGHT_HITSTUN_TICKS + LIGHT_HITSTOP_TICKS
	var scene := _scene(FAR, LOOKING_AWAY)
	scene.defender.push_from(FIRST_TICK, AGAINST_THE_FLIGHT)
	scene.duel.run_through(contact - 10)
	var body := scene.duel.fighter(DEFENDER).rig
	body.floor_on = false
	body.airborne(FLYING_AT, FLYING)
	MatrixRig.run_staged(scene.duel, contact, DEFENDER, ATTACKER, FACING)
	scene.duel.run_through(free + SPARE_TICKS)
	_assert_contact(scene, contact)
	_assert_in_the_air(scene, contact)
	_assert_hit(scene, contact, LIGHT_DAMAGE, LIGHT_HITSTOP_TICKS, free + SPARE_TICKS)
	var rows: Duel = scene.duel
	# Before the hit, the push brakes the flight by the air's control.
	var braked := rows.row_at(contact - 2).velocities[DEFENDER].x
	var braked_more := rows.row_at(contact - 1).velocities[DEFENDER].x
	var lost := braked - braked_more
	assert_float(lost).override_failure_message("the push did not brake the flight") \
			.is_equal_approx(AIR_ACCEL_PER_TICK_AT_60, 1e-3)
	# Frozen, the body stays where the contact tick left it.
	assert_vector(rows.row_at(thaw - 1).feet[DEFENDER]).is_equal_approx(
		rows.row_at(contact).feet[DEFENDER],
		Vector3.ONE * PLACE_HAIR,
	)
	# In the stun, the path: the same horizontal velocity on every tick, and gravity on each.
	var kept := rows.row_at(contact).velocities[DEFENDER]
	var violations: Array[String] = []
	for tick: int in range(thaw, free):
		var row := rows.row_at(tick)
		var velocity := row.velocities[DEFENDER]
		if absf(velocity.x - kept.x) > SPEED_HAIR or absf(velocity.z - kept.z) > SPEED_HAIR:
			violations.append("tick %d: horizontal velocity %s, had %s" % [tick, velocity, kept])
		if velocity.y >= rows.row_at(tick - 1).velocities[DEFENDER].y:
			violations.append("tick %d: no gravity, %.3f m/s" % [tick, velocity.y])
		if row.ends[DEFENDER].mode != FighterState.Mode.AIR:
			violations.append("tick %d: left the air" % tick)
		if row.fought[DEFENDER].action != FighterState.Action.HITSTUN:
			violations.append("tick %d: %s" % [tick, MatrixRig.line(row.fought[DEFENDER])])
	_assert_no(violations)
	# Free again, the push brakes the flight again.
	assert_int(rows.row_at(free).fought[DEFENDER].action).is_equal(FighterState.Action.NONE)
	assert_float(rows.row_at(free).velocities[DEFENDER].x).override_failure_message("no control") \
			.is_less(kept.x - 0.5 * AIR_ACCEL_PER_TICK_AT_60)
