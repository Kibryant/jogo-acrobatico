# Criterion 6 of TASK-12.5: the position matrix under the permanent SyncTest (rede.md §4;
# DEC-0025; DEC-0027 §3; combate.md, "A matriz no tick": "A SyncTest da matriz"), modelled on
# test/fighter/guard_break_sync_test.gd. The real Match runs in Sozinho with netfox's ticks
# advanced by hand (test/support/netfox_ticks.gd), and on every loop netfox is told to roll back 7
# ticks, the depth of a 220 ms ping at 60 ticks; the observer (test/support/sync_observer.gd)
# compares every resimulation of a fighter at a tick with the first result of that tick, the whole
# state, the two stamps of the strike per impulse included, found by reflection.
# The scenario, matriz, has three beats, on a wall and before a hook face the test builds in the
# arena's empty north-west corner. Fighter 0 jumps beside fighter 1 and strikes down at it: the
# strike that descends lands. Fighter 0 walks to its post, 1,5 m from the wall's face; fighter 1
# runs on the wall past it and takes a light: the run ends on the contact + 5. Fighter 1 walks
# back, hooks the face beyond fighter 0 and is pulled past it, 1,5 m to its other side, and takes
# a light: the grapple lets go on the contact + 5. A second scenario, impulso, is the wall's
# strike of one fighter: the wall jump, the strike, a light the spent flight refuses, the double
# jump on the next tick, and the strike again.
# Nothing may diverge; every cue once per event; and with either stamp out of what netfox
# records, the test must diverge, or it has lost its teeth.
extends GdUnitTestSuite

const NetfoxTicks := preload("res://test/support/netfox_ticks.gd")
const SyncObserver := preload("res://test/support/sync_observer.gd")
const AimAt := preload("res://test/support/aim_at.gd")
const MatrixRig := preload("res://test/core/fighter/matrix_rig.gd")
const MATCH_SCENE := preload("res://match/match.tscn")

## Ticks netfox rolls back on every loop: the depth of a 220 ms ping at 60 ticks (rede.md §4).
const DEPTH := 7

const AIR_LIGHT := &"air_light" # glossario.md, "Golpe que desce"
const FORWARD := Vector2(0, 1) # move.y goes forward, relative to the yaw
# The wall, 8 m tall and 1 m thick, its face looking east (+X) at x = -37, from z = 13 to 39, in
# the corner the SyncTest's parede uses (test/fighter/fighter_sync_test.gd); and the hook face,
# 10 m tall, looking back (-Z) at z = 38, east of the wall.
const WALL_NAME := &"MatrizParede"
const WALL_FACE_X := -37.0
const WALL_FROM_Z := 13.0
const WALL_TO_Z := 39.0
const WALL_HEIGHT := 8.0
const THICKNESS := 1.0
const HOOK_NAME := &"MatrizAlvo"
const HOOK_FACE_Z := 38.0
const HOOK_CENTER_X := -33.5
const HOOK_WIDTH := 6.0
const HOOK_HEIGHT := 10.0
# Fighter 1 starts where the long runner of parede starts; fighter 0 starts 1,2 m beyond it along
# +Z, within the strike that descends of a jump (combate.md, "O exemplo": with the feet 1,2 m up,
# the cone touches from 0,45 to 1,84 m) and beyond the 0,70 m of the bodies in contact.
const STARTS: Array[Vector3] = [Vector3(-35.5, 0, 13.2), Vector3(-35.5, 0, 12)]
const APART_M := 1.2
# Fighter 0's post: 1,5 m east of where the runner's axis passes on the wall, a capsule radius of
# 0,35 m from the face, well inside the light's 2,0 m of blade (combate.md, "A lâmina e o
# contato").
const PASS_BESIDE_M := 1.5
const POST := Vector3(-35.15, 0, 26)
# The run into the wall: full speed along +Z with a quarter of it into the wall, about 14°, so
# the speed along it is 6,8 m/s, above the 4 of the entry (movimento.md, "Corrida na parede"),
# jumping 0,3 m before the capsule touches the face, so the run starts below the jump's apex
# and the light's plane, 1,3 m up, crosses the runner's capsule.
const INTO_THE_WALL := Vector3(-0.25, 0, 1)
const JUMP_BEFORE_FACE_M := 0.3
# The swing at the runner: the windup of 15 ticks at the run's 8 m/s is 2,0 m, so the light is
# pressed when the runner is that far short of fighter 0, and the arc meets it as it passes.
const SWING_AHEAD_OF_THE_RUNNER_M := 2.05
# The pull: fighter 1 hooks from 6 m short of fighter 0, 1,5 m to its other side, a point 3 m up
# on the hook face; at 18 m/s the pull passes fighter 0 about 20 ticks after it starts, some 1 m
# up, so the light is pressed 2 ticks into the pull.
const PULL_RUN_UP_M := 6.0
const HOOK_POINT_HEIGHT_M := 3.0
const PULL_TICKS_BEFORE_THE_SWING := 2
# The body stops from the run's 7 m/s in 100 ms, some 0,35 m (movimento.md, "Chão").
const STOP_BEFORE_M := 0.35
const REST_TICKS := 6 # ticks standing before the next step of a script: arithmetic
# Ticks on the wall before the wall jump of impulso, as the climber of parede.
const RUN_BEFORE_WALL_JUMP := 6
# combate.md, "A lâmina e o contato": "Convergência: 2,0 na espada".
const SWORD_CONVERGENCE_M := 2.0
# combate.md, "Os golpes e as defesas": the light, and the strike that descends, cost 8;
# "O hitstop e o tremor": "Leve acerta: os dois, 4 ticks"; "A matriz no tick": "Com o leve,
# C + 5".
const LIGHT_COST := 8.0
const LIGHT_HITSTOP_TICKS := 4
const MAX_HEALTH := 100 # partida.md, "A vida sem partida"
# The ceilings of the scenarios: each ends once its bots are done.
const LOOPS := 900
const IMPULSO_LOOPS := 300
# The self-test of the strike's stamp needs only the first beat: the jump and the strike.
const SELF_TEST_LOOPS := 70
# What matriz must have done: one strike that descends, paid 8, that hit; three hits on fighter 1,
# one of them on the wall and one in the pull; one run ended and one grapple let go by a hit,
# each on the contact + 5.
const STRIKES := 1
const HITS := 3
# What impulso must have done: two strikes, a light refused between them, and the wall jump and
# the double jump among its impulses.
const IMPULSO_STRIKES := 2
const CUES_AT_LEAST := 3 # the three swings of matriz: at least a cue each (DEC-0031 §6)
const HAIR := 1e-3 # m: a millimetre of slack on the spawn distance, not a design number

var _first_tick := 0
var _first_state_tick := 0


func before_test() -> void:
	NetfoxTicks.reset()


func after_test() -> void:
	if NetworkRollback.before_loop.is_connected(_force_rollback):
		NetworkRollback.before_loop.disconnect(_force_rollback)
	NetfoxTicks.reset()


func test_the_matrix_scenario_resimulates_with_zero_divergence() -> void:
	var observer := await _matriz(LOOPS)
	var message := "%s diverged:\n%s" % [observer.scenario, "\n".join(observer.shown)]
	assert_int(observer.mismatches).override_failure_message(message).is_equal(0)
	assert_int(observer.paths["not_recorded"]).is_equal(0)
	# The strike that descends, and its hit on the fighter below.
	assert_int(observer.paths["air_lights"]).is_equal(STRIKES)
	assert_int(observer.paths["air_lights_of_8"]).is_equal(STRIKES)
	assert_int(observer.paths["hits_from_the_air"]).is_equal(1)
	# The hit on the wall: the run ends on the contact + 5.
	assert_int(observer.paths["hits_on_the_wall"]).is_equal(1)
	assert_int(observer.paths["knock_offs"]).is_equal(1)
	assert_int(observer.paths["knock_offs_on_time"]).is_equal(1)
	# The hit in the pull: the grapple lets go on the contact + 5.
	assert_int(observer.paths["hits_in_the_pull"]).is_equal(1)
	assert_int(observer.paths["releases_by_a_hit"]).is_equal(1)
	assert_int(observer.paths["releases_on_time"]).is_equal(1)
	assert_int(observer.paths["hits"]).is_equal(HITS)
	assert_int(observer.paths["bots_done"]).is_equal(STARTS.size())
	# Every cue once per event, never again in the resimulations (DEC-0031 §6).
	_assert_cues(observer, CUES_AT_LEAST)


func test_the_walls_strike_scenario_resimulates_with_zero_divergence() -> void:
	var observer := await _impulso(IMPULSO_LOOPS)
	var message := "%s diverged:\n%s" % [observer.scenario, "\n".join(observer.shown)]
	assert_int(observer.mismatches).override_failure_message(message).is_equal(0)
	assert_int(observer.paths["not_recorded"]).is_equal(0)
	assert_int(observer.paths["air_lights"]).is_equal(IMPULSO_STRIKES)
	assert_int(observer.paths["air_lights_of_8"]).is_equal(IMPULSO_STRIKES)
	assert_int(observer.paths["refused_lights"]).is_equal(1)
	assert_int(observer.paths["wall_jumps"]).is_equal(1)
	assert_int(observer.paths["double_jumps"]).is_equal(1)
	assert_int(observer.paths["bots_done"]).is_equal(1)


# The poison of criterion 6, the strike's stamp: with air_light_tick out of what netfox records, a
# rollback across the fire restores the rest and keeps the present stamp, so the resimulated fire
# tick finds the flight's strike already spent and the strike does not come out again: the test
# must diverge.
func test_the_strikes_stamp_netfox_does_not_record_makes_the_sync_test_diverge() -> void:
	var observer := await _matriz(SELF_TEST_LOOPS, ":state:air_light_tick")
	assert_int(observer.paths["not_recorded"]) \
			.override_failure_message(":state:air_light_tick is not among what netfox records") \
			.is_equal(0)
	assert_int(observer.paths["air_lights"]).is_greater(0)
	assert_int(observer.mismatches).is_greater(0)


# The poison of criterion 6, the impulse's stamp: with impulse_tick out of what netfox records, a
# rollback across the double jump restores the rest and keeps the present impulse, so the tick
# before it, on which the spent flight refused a light, resimulates with a strike to give and the
# light comes out: the test must diverge.
func test_the_impulses_stamp_netfox_does_not_record_makes_the_sync_test_diverge() -> void:
	var observer := await _impulso(IMPULSO_LOOPS, ":state:impulse_tick")
	assert_int(observer.paths["not_recorded"]) \
			.override_failure_message(":state:impulse_tick is not among what netfox records") \
			.is_equal(0)
	assert_int(observer.paths["air_lights"]).is_greater(0)
	assert_int(observer.paths["refused_lights"]).is_greater(0)
	assert_int(observer.paths["double_jumps"]).is_greater(0)
	assert_int(observer.mismatches).is_greater(0)


# As many cues as events, and at least as many events as `at_least`; the cues are read before the
# match goes.
func _assert_cues(observer: SyncObserver, at_least: int) -> void:
	var cues := "%s: %d cues presented, %d events, at least %d expected" % [
		observer.scenario,
		observer.paths["cues_presented"],
		observer.paths["cue_events"],
		at_least,
	]
	assert_int(observer.paths["cues_presented"]).override_failure_message(cues).is_equal(
		observer.paths["cue_events"]
	)
	assert_int(observer.paths["cue_events"]).override_failure_message(cues).is_greater_equal(
		at_least
	)


func _matriz(loops: int, hidden := "") -> SyncObserver:
	var missing: Array[String] = []
	var game_match := await _match_with(STARTS, hidden, missing)
	_build(game_match.arena)
	var fighters := game_match.fighters
	var apart := fighters[0].position.distance_to(fighters[1].position)
	assert_float(apart).override_failure_message("not within reach").is_equal_approx(APART_M, HAIR)
	for fighter: Fighter in fighters:
		assert_int(fighter.state.health).override_failure_message("spawned without health") \
				.is_equal(MAX_HEALTH)
	var striker := StrikerBot.new(fighters[0], fighters[1], game_match.config)
	var runner := RunnerBot.new(fighters[1], striker, game_match.config)
	var beats: Array[Beats] = [
		Beats.new(fighters[0], fighters[1]),
		Beats.new(fighters[1], fighters[0]),
	]
	var observer := _start(
		game_match,
		"matriz" if hidden.is_empty() else "matriz without " + hidden,
	)
	for _loop: int in loops:
		if striker.done() and runner.done():
			break
		striker.drive()
		runner.drive()
		NetfoxTicks.run_loop()
		for path: Beats in beats:
			path.observe()
	for path: Beats in beats:
		path.add_to(observer.paths)
	observer.paths["bots_done"] = (1 if striker.done() else 0) + (1 if runner.done() else 0)
	observer.paths["not_recorded"] = missing.size()
	observer.paths["cues_presented"] = game_match.cues.presented
	observer.paths["cue_events"] = game_match.cues.events
	return _finish(observer, game_match)


func _impulso(loops: int, hidden := "") -> SyncObserver:
	var missing: Array[String] = []
	var starts: Array[Vector3] = [STARTS[1]]
	var game_match := await _match_with(starts, hidden, missing)
	_build(game_match.arena)
	var fighter := game_match.fighters[0]
	var bot := WallStrikeBot.new(fighter, game_match.config)
	var path := Beats.new(fighter, fighter)
	var observer := _start(
		game_match,
		"impulso" if hidden.is_empty() else "impulso without " + hidden,
	)
	for _loop: int in loops:
		if bot.done():
			break
		bot.drive()
		NetfoxTicks.run_loop()
		path.observe()
	path.add_to(observer.paths)
	observer.paths["refused_lights"] = bot.refusals
	observer.paths["bots_done"] = 1 if bot.done() else 0
	observer.paths["not_recorded"] = missing.size()
	return _finish(observer, game_match)


# The wall and the hook face, built in the arena at run time on the world's layer, so their paths
# relative to it are their names (DEC-0042 §2).
func _build(arena: Node3D) -> void:
	_box(
		arena,
		WALL_NAME,
		Vector3(WALL_FACE_X - THICKNESS / 2.0, WALL_HEIGHT / 2.0, (WALL_FROM_Z + WALL_TO_Z) / 2.0),
		Vector3(THICKNESS, WALL_HEIGHT, WALL_TO_Z - WALL_FROM_Z),
	)
	_box(
		arena,
		HOOK_NAME,
		Vector3(HOOK_CENTER_X, HOOK_HEIGHT / 2.0, HOOK_FACE_Z + THICKNESS / 2.0),
		Vector3(HOOK_WIDTH, HOOK_HEIGHT, THICKNESS),
	)


func _box(arena: Node3D, box_name: StringName, center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = box_name
	body.collision_layer = PhysicsLayers.WORLD
	body.position = center
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	arena.add_child(body)


# A Match in the tree with a fighter of each slot standing at its start, placed before netfox
# records its first state: the RollbackSynchronizer registers with call_deferred. The ticks then
# run inside a physics frame (test/support/netfox_ticks.gd). hidden, when not empty, is a state
# property taken out of what netfox records, for the self-tests; a property netfox does not record
# to begin with is added to `missing`.
func _match_with(starts: Array[Vector3], hidden: String, missing: Array[String]) -> Match:
	var node := MATCH_SCENE.instantiate()
	assert(node is Match, "match.tscn must have a Match at its root")
	var game_match := node as Match
	add_child(game_match)
	for slot: int in starts.size():
		var fighter := game_match.spawn_fighter(slot, multiplayer.get_unique_id())
		fighter.position = starts[slot]
		if not hidden.is_empty() and not _stop_recording(fighter, hidden):
			missing.append(hidden)
	await get_tree().process_frame
	await get_tree().physics_frame
	return game_match


# Takes a property out of what netfox records for this fighter, before its synchronizer processes
# its settings; the production scene stays untouched. False when netfox did not record it.
func _stop_recording(fighter: Fighter, property: String) -> bool:
	var synchronizer := _synchronizer(fighter)
	var kept: Array[String] = []
	for recorded: String in synchronizer.state_properties:
		if recorded != property:
			kept.append(recorded)
	if kept.size() == synchronizer.state_properties.size():
		return false
	synchronizer.state_properties = kept
	return true


func _synchronizer(fighter: Fighter) -> RollbackSynchronizer:
	var node := fighter.get_node(^"RollbackSynchronizer")
	assert(node is RollbackSynchronizer, "the fighter must have a RollbackSynchronizer")
	return node as RollbackSynchronizer


# From the next loop on, netfox rolls back DEPTH ticks on every loop, watched by an observer.
func _start(game_match: Match, scenario: String) -> SyncObserver:
	_first_tick = NetworkTime.tick
	# netfox seeds a fighter's history at its synchronizer's spawn tick; nothing older can be
	# restored, so the forced rollback never asks for it.
	_first_state_tick = _first_tick
	for fighter: Fighter in game_match.fighters:
		var spawn_tick: int = _synchronizer(fighter).spawn_tick
		_first_state_tick = maxi(_first_state_tick, spawn_tick)
	NetworkRollback.before_loop.connect(_force_rollback)
	return SyncObserver.new(scenario, game_match.fighters)


# Ends the run: prints its summary, checks that netfox resimulated every tick the forced rollback
# owed, and frees the match.
func _finish(observer: SyncObserver, game_match: Match) -> SyncObserver:
	NetworkRollback.before_loop.disconnect(_force_rollback)
	observer.stop()
	print(observer.summary())
	var owed := _owed_resimulations(NetworkTime.tick)
	var resimulated := observer.resimulated_ticks
	var message := "%s: %d ticks resimulated, %d owed" % [observer.scenario, resimulated, owed]
	assert_int(resimulated).override_failure_message(message).is_equal(owed)
	game_match.free()
	NetfoxTicks.reset()
	return observer


# On netfox's before_loop. notify_resimulation_start keeps the oldest tick asked for, so the
# Match's own request, the first tick of the loop, composes with this one.
func _force_rollback() -> void:
	NetworkRollback.notify_resimulation_start(maxi(NetworkTime.tick - DEPTH, _first_state_tick))


# The resimulations netfox owes the run up to the loop that ends at `present`: the loop of a fresh
# tick t restores the state of max(t + 1 - DEPTH, first state) and simulates from there to t.
func _owed_resimulations(present: int) -> int:
	var owed := 0
	for tick: int in range(_first_tick, present):
		var from := mini(tick, maxi(tick + 1 - DEPTH, _first_state_tick))
		owed += tick - from
	return owed


# A scripted player: before each tick loop it speaks for one fighter through the calls the keys
# use too (FighterInput.sample_frame and the presses), reading the state on screen.
class Bot:
	var fighter: Fighter
	var _config: MovementConfig
	var _floor_ticks := 0


	func _init(played: Fighter, config: MovementConfig) -> void:
		fighter = played
		_config = config


	func _track_floor() -> void:
		_floor_ticks = _floor_ticks + 1 if fighter.state.on_floor else 0


	# Standing on the floor, rested, with no action: ready for the next step of the script.
	func _rested() -> bool:
		var state := fighter.state
		var idle := state.action == FighterState.Action.NONE
		return state.on_floor and _floor_ticks > REST_TICKS and idle


	# The yaw that looks along a horizontal world direction: yaw 0 looks down -Z, and forward
	# turned by yaw is (-sin(yaw), 0, -cos(yaw)).
	static func yaw_along(direction: Vector3) -> float:
		return atan2(-direction.x, -direction.z)


	# The camera's yaw that sends the sword along a horizontal world direction (combate.md, "A
	# espada na mira"): the swing turns asin(side / convergence) to the right of the camera.
	func sword_camera(direction: Vector3) -> float:
		return MatrixRig.camera_for(yaw_along(direction), _config.aim_side, SWORD_CONVERGENCE_M)


	# Full input along a horizontal world direction, the body looking where it runs.
	func run(direction: Vector3) -> void:
		fighter.input.sample_frame(FORWARD, yaw_along(direction))


	# No push, the camera on yaw.
	func stand(yaw: float) -> void:
		fighter.input.sample_frame(Vector2.ZERO, yaw)


	# Runs toward the wall's face along +Z, jumping just before the capsule touches it; true once
	# the run on the wall has started.
	func run_into_the_wall() -> bool:
		run(INTO_THE_WALL.normalized())
		var touch_x := WALL_FACE_X + _config.capsule_radius
		if fighter.state.on_floor and fighter.position.x <= touch_x + JUMP_BEFORE_FACE_M:
			fighter.input.press_jump()
		return fighter.state.mode == FighterState.Mode.WALL_RUN


# Fighter 0 of matriz: it jumps beside the other and strikes down at it, walks to its post beside
# the wall, swings at the other as it runs past on the wall, turns around and swings at it as it
# is pulled past on the other side.
class StrikerBot:
	extends Bot

	enum Step {
		STAND,
		JUMPED,
		STRIKING,
		TO_POST,
		WATCH_THE_WALL,
		SWING_AT_THE_WALL,
		WATCH_THE_PULL,
		SWING_AT_THE_PULL,
		DONE,
	}

	var _step := Step.STAND
	var _other: Fighter


	func _init(played: Fighter, other: Fighter, config: MovementConfig) -> void:
		super(played, config)
		_other = other


	func done() -> bool:
		return _step == Step.DONE


	# At its post, watching the wall or past that.
	func at_post() -> bool:
		return _step >= Step.WATCH_THE_WALL


	func drive() -> void:
		_track_floor()
		var state := fighter.state
		var toward := _other.position - fighter.position
		toward.y = 0.0
		match _step:
			Step.STAND:
				stand(sword_camera(toward))
				if _rested():
					fighter.input.press_jump()
					_step = Step.JUMPED
			Step.JUMPED:
				stand(sword_camera(toward))
				if state.mode == FighterState.Mode.AIR:
					fighter.input.press_light_attack()
					_step = Step.STRIKING
			Step.STRIKING:
				stand(sword_camera(toward))
				if _rested():
					_step = Step.TO_POST
			Step.TO_POST:
				var left := POST - fighter.position
				left.y = 0.0
				if left.length() > STOP_BEFORE_M:
					run(left)
				else:
					stand(sword_camera(Vector3.LEFT))
					if _rested():
						_step = Step.WATCH_THE_WALL
			Step.WATCH_THE_WALL:
				stand(sword_camera(Vector3.LEFT))
				var on_the_wall := _other.state.mode == FighterState.Mode.WALL_RUN
				var near := _other.position.z >= fighter.position.z - SWING_AHEAD_OF_THE_RUNNER_M
				if on_the_wall and near:
					fighter.input.press_light_attack()
					_step = Step.SWING_AT_THE_WALL
			Step.SWING_AT_THE_WALL:
				stand(sword_camera(Vector3.LEFT))
				if _rested() and not Combat.swinging(state):
					_step = Step.WATCH_THE_PULL
			Step.WATCH_THE_PULL:
				stand(sword_camera(Vector3.RIGHT))
				var pulled := _other.state.mode == FighterState.Mode.GRAPPLE
				var into := NetworkTime.tick - _other.state.mode_since
				if pulled and into >= PULL_TICKS_BEFORE_THE_SWING:
					fighter.input.press_light_attack()
					_step = Step.SWING_AT_THE_PULL
			Step.SWING_AT_THE_PULL:
				stand(sword_camera(Vector3.RIGHT))
				if _rested() and NetworkTime.tick - state.action_since > REST_TICKS:
					_step = Step.DONE
			Step.DONE:
				stand(sword_camera(Vector3.RIGHT))


# Fighter 1 of matriz: it stands under the first strike, runs on the wall past the other's post
# until a hit ends its run, walks around the other to 6 m short of it on its other side, hooks
# the face beyond it and is pulled past it until a hit lets the grapple go.
class RunnerBot:
	extends Bot

	enum Step {
		STAND,
		RUN_IN,
		ON_THE_WALL,
		FALLEN,
		GO_BESIDE,
		GO_BACK,
		HOOK,
		PULLED,
		LANDING,
		DONE,
	}

	var _step := Step.STAND
	var _striker: StrikerBot
	var _pressed_tick := FighterState.NEVER


	func _init(played: Fighter, striker: StrikerBot, config: MovementConfig) -> void:
		super(played, config)
		_striker = striker


	func done() -> bool:
		return _step == Step.DONE


	func drive() -> void:
		_track_floor()
		var state := fighter.state
		var where := fighter.position
		var post := _striker.fighter.position
		match _step:
			Step.STAND:
				stand(state.facing_yaw)
				if _striker.at_post() and _rested():
					_step = Step.RUN_IN
			Step.RUN_IN:
				if run_into_the_wall():
					_step = Step.ON_THE_WALL
			Step.ON_THE_WALL:
				# The run is committed: the stick only acts once it is over (DEC-0041).
				stand(state.facing_yaw)
				if state.mode != FighterState.Mode.WALL_RUN:
					_step = Step.FALLEN
			Step.FALLEN:
				stand(state.facing_yaw)
				if _rested():
					_step = Step.GO_BESIDE
			Step.GO_BESIDE:
				if where.x < post.x + PASS_BESIDE_M - STOP_BEFORE_M:
					run(Vector3.RIGHT)
				else:
					stand(state.facing_yaw)
					if _rested():
						_step = Step.GO_BACK
			Step.GO_BACK:
				if where.z > post.z - PULL_RUN_UP_M + STOP_BEFORE_M:
					run(Vector3.FORWARD)
				else:
					stand(state.facing_yaw)
					if _rested():
						_step = Step.HOOK
			Step.HOOK:
				var point := Vector3(where.x, HOOK_POINT_HEIGHT_M, HOOK_FACE_Z)
				var yaw := AimAt.yaw_to(where, point, _config)
				fighter.input.sample_frame(Vector2.ZERO, yaw, AimAt.pitch_to(where, point, _config))
				fighter.input.press_grapple()
				_pressed_tick = NetworkTime.tick
				_step = Step.PULLED
			Step.PULLED:
				stand(state.facing_yaw)
				if state.grapple_end_tick > _pressed_tick:
					_step = Step.LANDING
			Step.LANDING:
				stand(state.facing_yaw)
				if _rested():
					_step = Step.DONE
			Step.DONE:
				stand(state.facing_yaw)


# The one fighter of impulso: the wall's strike. It runs on the wall, wall-jumps, strikes on the
# next tick; once the strike is over, still in the wall jump's flight, it presses the light again,
# which the spent flight refuses, and on the next tick the jump, the double jump the wall renewed;
# then the light again, the strike of the new impulse, and it lands.
class WallStrikeBot:
	extends Bot

	enum Step {
		STAND,
		RUN_IN,
		ON_THE_WALL,
		WALL_JUMPED,
		STRIKING,
		REFUSED,
		DOUBLE_JUMPED,
		LANDING,
		DONE,
	}

	## Lights pressed in the air, with no action, that the next state shows waiting in the slot.
	var refusals := 0

	var _step := Step.STAND


	func done() -> bool:
		return _step == Step.DONE


	func drive() -> void:
		_track_floor()
		var state := fighter.state
		match _step:
			Step.STAND:
				stand(state.facing_yaw)
				if _rested():
					_step = Step.RUN_IN
			Step.RUN_IN:
				if run_into_the_wall():
					_step = Step.ON_THE_WALL
			Step.ON_THE_WALL:
				stand(state.facing_yaw)
				if NetworkTime.tick - state.mode_since >= RUN_BEFORE_WALL_JUMP:
					fighter.input.press_jump()
					_step = Step.WALL_JUMPED
			Step.WALL_JUMPED:
				stand(state.facing_yaw)
				if state.mode == FighterState.Mode.AIR:
					fighter.input.press_light_attack()
					_step = Step.STRIKING
			Step.STRIKING:
				stand(state.facing_yaw)
				var over := state.action == FighterState.Action.NONE
				var struck := MatrixRig.air_light_tick(state) > state.wall_jump_tick
				if over and struck and state.mode == FighterState.Mode.AIR:
					fighter.input.press_light_attack()
					_step = Step.REFUSED
				elif _rested():
					_step = Step.DONE
			Step.REFUSED:
				stand(state.facing_yaw)
				var waiting := state.buffered_command == FighterCommand.LIGHT_ATTACK
				if waiting and state.action == FighterState.Action.NONE:
					refusals += 1
				fighter.input.press_jump()
				_step = Step.DOUBLE_JUMPED
			Step.DOUBLE_JUMPED:
				stand(state.facing_yaw)
				fighter.input.press_light_attack()
				_step = Step.LANDING
			Step.LANDING:
				stand(state.facing_yaw)
				if _rested():
					_step = Step.DONE
			Step.DONE:
				stand(state.facing_yaw)


# The paths of one fighter through the matrix, read on the fresh tick of every loop, from the
# state on screen, every event counted by the state entering it against the tick before (F-187):
# strikes that descend whose windup began and those that cost exactly 8; hits taken (the hurt
# stamp moved), those whose attacker's contact was a strike that descends, those taken on the
# wall and in the pull; runs ended in the hitstun, and those ended on the contact + 5; grapples
# let go in the hitstun, and those on the contact + 5; wall jumps and double jumps.
class Beats:
	var air_lights := 0
	var air_lights_of_8 := 0
	var hits := 0
	var hits_from_the_air := 0
	var hits_on_the_wall := 0
	var hits_in_the_pull := 0
	var knock_offs := 0
	var knock_offs_on_time := 0
	var releases_by_a_hit := 0
	var releases_on_time := 0
	var wall_jumps := 0
	var double_jumps := 0

	var _fighter: Fighter
	var _attacker: Fighter
	var _before: FighterState
	var _config: MovementConfig


	func _init(watched: Fighter, attacker: Fighter) -> void:
		_fighter = watched
		_attacker = attacker
		_before = watched.state.copy()
		_config = watched.config


	func observe() -> void:
		var state := _fighter.state
		var tick := NetworkTime.tick - 1
		var striking := _striking(state)
		if striking and not _striking(_before):
			air_lights += 1
			var paid := Stamina.at(_before, _config, tick) - Stamina.at(state, _config, tick)
			if absf(paid - LIGHT_COST) < 1e-6:
				air_lights_of_8 += 1
		if state.hurt_tick != _before.hurt_tick:
			hits += 1
			var by := _attacker.state
			if by.contact_tick == state.hurt_tick and by.contact_move == AIR_LIGHT:
				hits_from_the_air += 1
			if _before.mode == FighterState.Mode.WALL_RUN:
				hits_on_the_wall += 1
			if _before.mode == FighterState.Mode.GRAPPLE:
				hits_in_the_pull += 1
		var stunned := state.action == FighterState.Action.HITSTUN
		var left_the_wall := (
			_before.mode == FighterState.Mode.WALL_RUN and state.mode == FighterState.Mode.AIR
		)
		if left_the_wall and stunned:
			knock_offs += 1
			if tick == state.hurt_tick + 1 + LIGHT_HITSTOP_TICKS:
				knock_offs_on_time += 1
		if state.grapple_end_tick != _before.grapple_end_tick and stunned:
			releases_by_a_hit += 1
			if state.grapple_end_tick == state.hurt_tick + 1 + LIGHT_HITSTOP_TICKS:
				releases_on_time += 1
		if state.wall_jump_tick != _before.wall_jump_tick:
			wall_jumps += 1
		if state.double_jump_tick != _before.double_jump_tick:
			if state.double_jump_tick != FighterState.NEVER:
				double_jumps += 1
		_before = state.copy()


	static func _striking(state: FighterState) -> bool:
		return state.action == FighterState.Action.WINDUP and state.action_move == AIR_LIGHT


	# Adds this fighter's counters to a scenario's paths, summed over its fighters.
	func add_to(paths: Dictionary[String, int]) -> void:
		var mine: Dictionary[String, int] = {
			"air_lights": air_lights,
			"air_lights_of_8": air_lights_of_8,
			"hits": hits,
			"hits_from_the_air": hits_from_the_air,
			"hits_on_the_wall": hits_on_the_wall,
			"hits_in_the_pull": hits_in_the_pull,
			"knock_offs": knock_offs,
			"knock_offs_on_time": knock_offs_on_time,
			"releases_by_a_hit": releases_by_a_hit,
			"releases_on_time": releases_on_time,
			"wall_jumps": wall_jumps,
			"double_jumps": double_jumps,
		}
		for path: String in mine:
			if not paths.has(path):
				paths[path] = 0
			paths[path] += mine[path]
