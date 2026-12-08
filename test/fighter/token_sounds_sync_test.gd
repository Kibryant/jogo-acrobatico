# Criterion 5 of TASK-12.6: the light's scene under the permanent SyncTest (rede.md §4; DEC-0025;
# DEC-0027 §3) presents as many sounds as events, as the visual cues do (DEC-0031 §6). It is the
# scene leve of test/fighter/light_attack_sync_test.gd: the real Match in Sozinho with netfox's
# ticks advanced by hand (test/support/netfox_ticks.gd), netfox told to roll back 7 ticks on every
# loop, the depth of a 220 ms ping at 60 ticks, and the observer (test/support/sync_observer.gd)
# comparing every resimulation with the first result of its tick. Two fighters 2,0 m apart, facing
# each other, swing four lights: both on the same tick, the trade, then one each; each lands. Each
# light plays three sounds, its windup's "whoosh", its active's "swish" and the "thud" of the hit it
# lands, so the scene's events are 12, and the sounds presented must be 12 too, never one more for
# the up to 7 runs of each tick, once new and up to 6 times again (each loop runs the fresh tick and
# the 6 before it). The match's own TokenSounds, headless, counts the decision to play; a second
# one, given the sounds, creates one player for each.
extends GdUnitTestSuite

const NetfoxTicks := preload("res://test/support/netfox_ticks.gd")
const SyncObserver := preload("res://test/support/sync_observer.gd")
const MATCH_SCENE := preload("res://match/match.tscn")
const SOUNDS_V0 := "res://data/sounds_v0.tres"

## Ticks netfox rolls back on every loop: the depth of a 220 ms ping at 60 ticks (rede.md §4).
const DEPTH := 7

# The scene leve of test/fighter/light_attack_sync_test.gd: the two fighters on the flat floor west
# of the platform, 2,0 m apart along Z, the one at z = 6 looking down -Z (yaw 0) at the one at
# z = 4, which looks back (yaw pi); both press on the 3rd loop, the first alone on the 60th and the
# second alone on the 120th; 290 loops see every swing and its hit.
const STARTS: Array[Vector3] = [Vector3(-6, 0, 6), Vector3(-6, 0, 4)]
const YAWS: Array[float] = [0.0, PI]
const PRESSES: Array[Array] = [[3, 60], [3, 120]]
const LOOPS := 290
const LIGHTS := 4
const HAIR := 1e-3 # m: a millimetre of slack on the spawn distance, not a design number
const APART_M := 2.0

var _first_tick := 0
var _first_state_tick := 0
var _players_created := 0


func before_test() -> void:
	NetfoxTicks.reset()
	_players_created = 0


func after_test() -> void:
	if NetworkRollback.before_loop.is_connected(_force_rollback):
		NetworkRollback.before_loop.disconnect(_force_rollback)
	NetfoxTicks.reset()


func test_the_light_scene_presents_as_many_sounds_as_events() -> void:
	var game_match := await _match_with(STARTS)
	var fighters := game_match.fighters
	var apart := fighters[0].position.distance_to(fighters[1].position)
	assert_float(apart).override_failure_message("not within reach").is_equal_approx(APART_M, HAIR)
	var playing := TokenSounds.new()
	var resource: Resource = load(SOUNDS_V0)
	assert(resource is SoundsData, "%s must load as a SoundsData" % SOUNDS_V0)
	playing.sounds = resource as SoundsData
	playing.child_entered_tree.connect(_note_player)
	game_match.add_child(playing)
	var bots: Array[LightBot] = []
	for slot: int in fighters.size():
		playing.watch(fighters[slot])
		var press_loops: Array[int] = []
		press_loops.assign(PRESSES[slot])
		bots.append(LightBot.new(fighters[slot], YAWS[slot], press_loops))
	var observer := _start(game_match)
	var hits := 0
	var hurt: Array[int] = [FighterState.NEVER, FighterState.NEVER]
	for _loop: int in LOOPS:
		for bot: LightBot in bots:
			bot.drive()
		NetfoxTicks.run_loop()
		for slot: int in fighters.size():
			if fighters[slot].state.hurt_tick != hurt[slot]:
				hurt[slot] = fighters[slot].state.hurt_tick
				hits += 1
	var counted := game_match.token_sounds
	var summary := "leve: sounds_presented=%d sound_events=%d players=%d hits=%d" % [
		counted.presented,
		counted.events,
		_players_created,
		hits,
	]
	print(summary)
	assert_int(hits).override_failure_message(summary).is_equal(LIGHTS)
	# Three sounds a light: its windup, its active and the hit it lands.
	assert_int(counted.events).override_failure_message(summary).is_equal(3 * LIGHTS)
	assert_int(counted.presented).override_failure_message(summary).is_equal(counted.events)
	assert_int(playing.presented).override_failure_message(summary).is_equal(counted.events)
	assert_int(playing.events).override_failure_message(summary).is_equal(counted.events)
	assert_int(_players_created).override_failure_message(summary).is_equal(counted.events)
	# The visual cues of the same scene: a trail per swing and a flash per hit.
	assert_int(game_match.cues.presented).is_equal(game_match.cues.events)
	playing.free()
	_finish(observer, game_match)
	var message := "%s diverged:\n%s" % [observer.scenario, "\n".join(observer.shown)]
	assert_int(observer.mismatches).override_failure_message(message).is_equal(0)


func _note_player(node: Node) -> void:
	if node is AudioStreamPlayer3D:
		_players_created += 1


# A Match in the tree with a fighter of each slot standing at its start, placed before netfox
# records its first state: the RollbackSynchronizer registers with call_deferred. The ticks then
# run inside a physics frame (test/support/netfox_ticks.gd).
func _match_with(starts: Array[Vector3]) -> Match:
	var node := MATCH_SCENE.instantiate()
	assert(node is Match, "match.tscn must have a Match at its root")
	var game_match := node as Match
	add_child(game_match)
	for slot: int in starts.size():
		var fighter := game_match.spawn_fighter(slot, multiplayer.get_unique_id())
		fighter.position = starts[slot]
	await get_tree().process_frame
	await get_tree().physics_frame
	return game_match


func _synchronizer(fighter: Fighter) -> RollbackSynchronizer:
	var node := fighter.get_node(^"RollbackSynchronizer")
	assert(node is RollbackSynchronizer, "the fighter must have a RollbackSynchronizer")
	return node as RollbackSynchronizer


# From the next loop on, netfox rolls back DEPTH ticks on every loop, watched by an observer.
func _start(game_match: Match) -> SyncObserver:
	_first_tick = NetworkTime.tick
	# netfox seeds a fighter's history at its synchronizer's spawn tick; nothing older can be
	# restored, so the forced rollback never asks for it.
	_first_state_tick = _first_tick
	for fighter: Fighter in game_match.fighters:
		var spawn_tick: int = _synchronizer(fighter).spawn_tick
		_first_state_tick = maxi(_first_state_tick, spawn_tick)
	NetworkRollback.before_loop.connect(_force_rollback)
	return SyncObserver.new("leve", game_match.fighters)


# Ends the run: prints its summary, checks that netfox resimulated every tick the forced rollback
# owed, and frees the match.
func _finish(observer: SyncObserver, game_match: Match) -> void:
	NetworkRollback.before_loop.disconnect(_force_rollback)
	observer.stop()
	print(observer.summary())
	var owed := _owed_resimulations(NetworkTime.tick)
	var resimulated := observer.resimulated_ticks
	var message := "%s: %d ticks resimulated, %d owed" % [observer.scenario, resimulated, owed]
	assert_int(resimulated).override_failure_message(message).is_equal(owed)
	game_match.free()
	NetfoxTicks.reset()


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


# A scripted player standing still, the camera held on the other fighter, who presses the light on
# the loops of its script through the call the mouse button uses too
# (FighterInput.press_light_attack).
class LightBot:
	var fighter: Fighter
	var yaw: float
	var presses: Array[int]
	var loop := 0


	func _init(played: Fighter, camera_yaw: float, press_loops: Array[int]) -> void:
		fighter = played
		yaw = camera_yaw
		presses = press_loops


	func drive() -> void:
		fighter.input.sample_frame(Vector2.ZERO, yaw)
		if presses.has(loop):
			fighter.input.press_light_attack()
		loop += 1
