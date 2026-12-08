# Criterion 7 of TASK-12.5, the tool Arthur plays it with: Sozinho's dummy of --dummy=lights
# (partida.md, "O boneco que encadeia leves"; F-223 §2; F-227 §1; DEC-0061 §2). It presses a light
# every 33 ticks, the light's own length (15 + 6 + 12; combate.md, "Os golpes e as defesas"), and
# nothing else; only in this mode it spends no stamina; and it stands in the middle of the 4 m pair
# between the east face of the Block3m and the west face of the ParedeLonga, 2,0 m from each
# (movimento.md, "Onde ficam na arena"). Its place and its free stamina are state, not input, so
# the replay's header carries the mode, and a replay of the session plays equal to the live game.
# The real Match runs in Sozinho with netfox's ticks advanced by hand (test/support/
# netfox_ticks.gd; DEC-0027 §3).
extends GdUnitTestSuite

const NetfoxTicks := preload("res://test/support/netfox_ticks.gd")
const MATCH_SCENE := preload("res://match/match.tscn")
const ReplayRun := preload("res://tools/replay_run.gd")

## partida.md, "O boneco que encadeia leves": "um leve a cada 33 ticks, o comprimento do próprio
## leve (15 + 6 + 12)".
const LIGHT_EVERY_TICKS := 33
## partida.md: "a 2,0 m de cada uma"; movimento.md, "Onde ficam na arena": the two faces "a 4 m
## uma da outra".
const FROM_EACH_FACE_M := 2.0
const PAIR_GAP_M := 4.0
## movimento.md, "Stamina": "Máximo: 100"; combate.md: the light costs 8.
const STAMINA_MAX := 100.0
const LIGHT_COST := 8.0
## Lights the session lets the dummy chain: more than the 12 a paying bar would hold (partida.md:
## "a barra acabaria em 12 leves").
const CHAINED_LIGHTS := 14
const FIRST_TICK := 6000
const HAIR := 1e-4

var _folder := ""


func before() -> void:
	_folder = OS.get_temp_dir().path_join("jogo-acrobatico-lights-%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_folder)


func after() -> void:
	for file: String in DirAccess.get_files_at(_folder):
		DirAccess.remove_absolute(_folder.path_join(file))
	DirAccess.remove_absolute(_folder)


func before_test() -> void:
	NetfoxTicks.reset()


func after_test() -> void:
	NetfoxTicks.reset()


# --dummy=lights is Sozinho's own play's, like the other modes: the dummy is on and chains lights,
# and the server, a client and --watch refuse it.
func test_dummy_lights_is_sozinhos_dummy_that_chains_lights() -> void:
	var options := LaunchOptions.parse(PackedStringArray(["--dummy=lights"]), false, true)
	assert_array(options.errors).is_empty()
	assert_bool(options.dummy).is_true()
	assert_bool(options.dummy_chains_lights).is_true()
	assert_bool(options.dummy_only_guard_breaks).is_false()
	assert_bool(options.dummy_holds_guard).is_false()
	for other: String in ["--dummy=on", "--dummy=block", "--dummy=guard_break"]:
		var parsed := LaunchOptions.parse(PackedStringArray([other]), false, true)
		assert_bool(parsed.dummy_chains_lights).override_failure_message(other).is_false()
	# The server runs headless; --watch needs a screen.
	var refused: Dictionary[String, bool] = { "--server": false, "--watch=x.replay": true }
	for first: String in refused:
		var arguments := PackedStringArray([first, "--dummy=lights"])
		var parsed := LaunchOptions.parse(arguments, false, refused[first])
		assert_int(parsed.errors.size()).override_failure_message("%s" % arguments).is_equal(1)
		assert_bool(parsed.dummy_chains_lights).is_false()


# The place, read from the arena's own boxes: on the floor, 2,0 m from the Block3m's east face and
# from the ParedeLonga's west face, which stand 4 m apart, level with the Block3m's middle.
func test_the_dummy_stands_in_the_middle_of_the_pair_2_m_from_each_face() -> void:
	var node := Match.ARENA_SCENE.instantiate()
	assert(node is Arena, "arena.tscn must have an Arena at its root")
	var arena: Arena = auto_free(node)
	var point := Match.lights_dummy_point(arena)
	var west := _box(arena, ^"Block3m")
	var east := _box(arena, ^"ParedeLonga")
	var west_face := west.end.x
	var east_face := east.position.x
	assert_float(east_face - west_face).is_equal_approx(PAIR_GAP_M, HAIR)
	assert_float(point.x - west_face).is_equal_approx(FROM_EACH_FACE_M, HAIR)
	assert_float(east_face - point.x).is_equal_approx(FROM_EACH_FACE_M, HAIR)
	assert_float(point.y).is_equal_approx(0.0, HAIR)
	assert_float(point.z).is_between(west.position.z, west.end.z)
	assert_float(point.z).is_between(east.position.z, east.end.z)


# The presses: a light on every 33rd tick of its clock, never on its first, and nothing else.
func test_the_dummy_presses_a_light_every_33_ticks_and_nothing_else() -> void:
	var game_match := await _match()
	var dummy := game_match.attacking_dummy
	assert_int(dummy.period_ticks).is_equal(LIGHT_EVERY_TICKS)
	var violations: Array[String] = []
	for step: int in range(0, 4 * LIGHT_EVERY_TICKS + 1):
		var pressed := dummy.presses(dummy.start_tick + step)
		var expected: Array[StringName] = []
		if step > 0 and step % LIGHT_EVERY_TICKS == 0:
			expected.append(FighterCommand.LIGHT_ATTACK)
		if pressed != expected:
			violations.append("step %d: %s, expected %s" % [step, pressed, expected])
	assert_array(violations).is_empty()


# In play: the dummy chains more lights than a paying bar holds, one fired every 33 ticks, and its
# bar never moves; the player's light still costs 8.
func test_the_dummy_chains_lights_and_spends_no_stamina_while_the_player_pays() -> void:
	var game_match := await _match()
	var dummy := game_match.fighter_at(Match.DUMMY_SLOT)
	var player := game_match.fighter_at(Match.PLAYER_SLOT)
	assert_vector(dummy.position).is_equal_approx(
		Match.lights_dummy_point(game_match.arena),
		Vector3.ONE * HAIR,
	)
	var fires: Array[int] = []
	var was := false
	player.input.press_light_attack()
	for _loop: int in (CHAINED_LIGHTS + 1) * LIGHT_EVERY_TICKS:
		NetfoxTicks.run_loop()
		var state := dummy.state
		var now := state.action == FighterState.Action.WINDUP
		if now and not was:
			fires.append(state.action_since)
		was = now
		assert_float(Stamina.at(state, dummy.config, NetworkTime.tick)) \
				.override_failure_message("the dummy paid on tick %d" % NetworkTime.tick) \
				.is_equal_approx(STAMINA_MAX, HAIR)
	assert_int(fires.size()).is_greater_equal(CHAINED_LIGHTS)
	for index: int in range(1, fires.size()):
		assert_int(fires[index] - fires[index - 1]).is_equal(LIGHT_EVERY_TICKS)
	assert_int(player.state.stamina_spent_tick).is_not_equal(FighterState.NEVER)
	assert_float(player.state.stamina_at_spend).is_equal_approx(STAMINA_MAX - LIGHT_COST, HAIR)


# The replay: the header says the dummy chains lights, and the headless player places and arms it
# the same way, so the session plays equal to the live game on every tick; told it was the
# standard dummy, the same rows leave the live game.
func test_a_session_with_the_dummy_of_lights_replays_equal_to_the_live_game() -> void:
	var path := _folder.path_join("lights.replay")
	var text := await _record(path)
	assert_bool(text.contains("\n%s=%s\n" % [ReplayFile.DUMMY, ReplayFile.DUMMY_LIGHTS])).is_true()
	var replay := ReplayFile.parse(text)
	assert_array(replay.errors).is_empty()
	assert_bool(replay.lights_dummy()).is_true()
	var result := await ReplayRun.new().play(self, replay, replay.movement_data())
	assert_bool(result.checked).is_true()
	assert_int(result.first_apart).override_failure_message(result.describe()).is_equal(-1)
	var told_standard := text.replace(
		"\n%s=%s\n" % [ReplayFile.DUMMY, ReplayFile.DUMMY_LIGHTS],
		"\n%s=%s\n" % [ReplayFile.DUMMY, ReplayFile.DUMMY_STANDARD],
	)
	var standard := ReplayFile.parse(told_standard)
	assert_bool(standard.lights_dummy()).is_false()
	var apart := await ReplayRun.new().play(self, standard, standard.movement_data())
	assert_int(apart.first_apart).is_greater_equal(0)


# A file without the key, recorded before TASK-12.5, played the standard dummy: no error, no
# refusal for it, and written again with it; a value the format does not know is an error.
func test_a_file_without_the_dummy_key_played_the_standard_dummy() -> void:
	var path := _folder.path_join("standard.replay")
	var text := await _record(path, false)
	var line := "%s=%s\n" % [ReplayFile.DUMMY, ReplayFile.DUMMY_STANDARD]
	assert_bool(text.contains("\n" + line)).is_true()
	var without := ReplayFile.parse(text.replace(line, ""))
	assert_array(without.errors).is_empty()
	for refusal: String in without.refusals:
		assert_str(refusal).not_contains(ReplayFile.DUMMY)
	assert_bool(without.lights_dummy()).is_false()
	assert_str(without.header_text()).contains("\n" + line)
	var unknown := ReplayFile.parse(text.replace(line, "%s=dancing\n" % ReplayFile.DUMMY))
	assert_int(unknown.errors.size()).is_equal(1)
	assert_str(unknown.errors[0]).contains(ReplayFile.DUMMY)


# The dummy of lights stands at Match.DUMMY_SLOT: a file of one fighter that says it played one has
# no dummy to place, and is one error that names the key.
func test_a_file_of_one_fighter_with_the_dummy_of_lights_is_an_error() -> void:
	var path := _folder.path_join("alone.replay")
	var text := await _record(path)
	var lights := "\n%s=%s\n" % [ReplayFile.DUMMY, ReplayFile.DUMMY_LIGHTS]
	assert_bool(text.contains(lights)).is_true()
	assert_bool(text.contains("\nfighters=2\n")).is_true()
	var alone := ReplayFile.parse(text.replace("\nfighters=2\n", "\nfighters=1\n"))
	assert_int(alone.errors.size()).override_failure_message("%s" % [alone.errors]).is_equal(1)
	assert_str(alone.errors[0]).contains(ReplayFile.DUMMY)
	assert_bool(alone.lights_dummy()).is_true()
	var standard := text.replace(lights, "\n%s=%s\n" % [ReplayFile.DUMMY, "standard"])
	var alone_standard := ReplayFile.parse(standard.replace("\nfighters=2\n", "\nfighters=1\n"))
	for error: String in alone_standard.errors:
		assert_str(error).not_contains(ReplayFile.DUMMY)


# A match with the player at its spawn point and the dummy of lights, netfox's deferred setup done.
func _match() -> Match:
	var node := MATCH_SCENE.instantiate()
	assert(node is Match, "match.tscn must have a Match at its root")
	var game_match: Match = auto_free(node)
	add_child(game_match)
	var me := multiplayer.get_unique_id()
	var player := game_match.spawn_fighter(Match.PLAYER_SLOT, me)
	var dummy := game_match.spawn_fighter(Match.DUMMY_SLOT, me)
	game_match.make_lights_dummy(dummy)
	game_match.let_dummy_attack(dummy, player, false, false, true)
	await get_tree().process_frame
	await get_tree().physics_frame
	return game_match


# Records a session of the player standing and the dummy chaining lights, the dummy of lights or
# the standard one; returns the file's text.
func _record(path: String, lights := true) -> String:
	NetfoxTicks.reset()
	NetfoxTicks.set_tick(FIRST_TICK)
	var stage := SubViewport.new()
	stage.own_world_3d = true
	add_child(stage)
	var node := MATCH_SCENE.instantiate()
	assert(node is Match, "match.tscn must have a Match at its root")
	var game_match := node as Match
	stage.add_child(game_match)
	var me := multiplayer.get_unique_id()
	var player := game_match.spawn_fighter(Match.PLAYER_SLOT, me)
	var dummy := game_match.spawn_fighter(Match.DUMMY_SLOT, me)
	if lights:
		game_match.make_lights_dummy(dummy)
	game_match.let_dummy_attack(dummy, player, false, false, true)
	var fighters: Array[Fighter] = [player, dummy]
	var recorder := ReplayRecorder.new()
	stage.add_child(recorder)
	assert(recorder.start(game_match, fighters, path) == OK, "cannot record to %s" % path)
	await get_tree().process_frame
	await get_tree().physics_frame
	for _loop: int in CHAINED_LIGHTS * LIGHT_EVERY_TICKS:
		NetfoxTicks.run_loop()
	recorder.close()
	stage.free()
	NetfoxTicks.reset()
	return FileAccess.get_file_as_string(path)


# The box of a body of the arena with one box shape, in the arena's space.
static func _box(arena: Arena, path: NodePath) -> AABB:
	var body := arena.get_node(path)
	assert(body is Node3D, "the arena must have %s" % path)
	var collision := body.get_node(^"Collision")
	assert(collision is CollisionShape3D, "%s must have its Collision" % path)
	var shape := (collision as CollisionShape3D).shape
	assert(shape is BoxShape3D, "%s must be a box" % path)
	var size := (shape as BoxShape3D).size
	var centre := (body as Node3D).position + (collision as Node3D).position
	return AABB(centre - size / 2.0, size)
