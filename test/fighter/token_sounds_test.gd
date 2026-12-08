# Criteria 2 and 4 of TASK-12.6: each state of the token table plays its sound once, by the event's
# key, when it first shows in the displayed state, on the "leitura" bus, and a resimulation never
# plays it again (DEC-0031 §4 and §6; visual-e-audio.md, "Os três canais por estado" and "O som na
# tela"); without a screen the game creates no player, and the count goes on.
# The states are read two ways. By hand, a state put on a fighter of the real Match shows the sounds
# TokenSounds.shown_sounds names, and TokenSounds.sound_of picks the sound of sounds_v0.tres for
# each. Played, the real Match runs in Sozinho with netfox's ticks by hand (test/support/
# netfox_ticks.gd; DEC-0027 §3), and on every loop of the rollback tests netfox is told to roll back
# 7 ticks, the SyncTest's depth (rede.md §4): a TokenSounds given the sounds plays them even
# headless, and every player it creates is noted as it enters the tree.
extends GdUnitTestSuite

const NetfoxTicks := preload("res://test/support/netfox_ticks.gd")
const MATCH_SCENE := preload("res://match/match.tscn")
const SOUNDS_V0 := "res://data/sounds_v0.tres"

## Ticks netfox rolls back on every loop in the rollback tests: the SyncTest's depth (rede.md §4).
const DEPTH := 7
## Ticks the fighter stands before a press, so its first state is recorded.
const STAND_TICKS := 3
## A tick of the hand-built states, any tick well past the start.
const AT := 500
const HAIR := 1e-6 # floating-point slack, not a design number
# The moves' IDs (glossario.md, "Golpe leve", "Golpe carregado", "Quebra de guarda" and "Golpe que
# desce").
const LIGHT := &"light_attack"
const CHARGED := &"charged_attack"
const GUARD_BREAK := &"guard_break"
const AIR_LIGHT := &"air_light"

var _match: Match
var _fighter: Fighter
var _first_tick := 0
# The players a TokenSounds of a test created, by name, with their bus and stream, as they entered
# the tree.
var _created: Array[String] = []
var _buses: Array[StringName] = []
var _streams: Array[AudioStream] = []


func before_test() -> void:
	NetfoxTicks.reset()
	_created.clear()
	_buses.clear()
	_streams.clear()


func after_test() -> void:
	if NetworkRollback.before_loop.is_connected(_force_rollback):
		NetworkRollback.before_loop.disconnect(_force_rollback)
	NetfoxTicks.reset()


# A Match in the tree with one fighter, netfox's deferred setup done; the ticks then run inside a
# physics frame (test/support/netfox_ticks.gd).
func _start() -> void:
	var node := MATCH_SCENE.instantiate()
	assert(node is Match, "match.tscn must have a Match at its root")
	_match = auto_free(node)
	add_child(_match)
	_fighter = _match.spawn_fighter(0, multiplayer.get_unique_id())
	_first_tick = NetworkTime.tick
	await get_tree().process_frame
	await get_tree().physics_frame


# A second fighter 2,0 m dead ahead of the first, which looks down -Z: under the blade's tip.
func _add_target() -> Fighter:
	var target := _match.spawn_fighter(Match.DUMMY_SLOT, multiplayer.get_unique_id())
	target.position = _fighter.position + Vector3(0.0, 0.0, -2.0)
	await get_tree().process_frame
	await get_tree().physics_frame
	return target


func _stand(ticks: int) -> void:
	for _tick: int in ticks:
		_fighter.input.sample_frame(Vector2.ZERO, _fighter.state.facing_yaw)
		NetfoxTicks.run_loop()


func _force_rollback() -> void:
	NetworkRollback.notify_resimulation_start(maxi(NetworkTime.tick - DEPTH, _first_tick))


func _sounds_v0() -> SoundsData:
	var resource: Resource = load(SOUNDS_V0)
	assert(resource is SoundsData, "%s must load as a SoundsData" % SOUNDS_V0)
	return resource as SoundsData


# A TokenSounds of the test's own that plays the sounds of sounds_v0.tres even headless, watching
# fighters, its players noted as they enter the tree.
func _playing(fighters: Array[Fighter]) -> TokenSounds:
	var sounds := TokenSounds.new()
	sounds.sounds = _sounds_v0()
	sounds.child_entered_tree.connect(_note)
	_match.add_child(sounds)
	for fighter: Fighter in fighters:
		sounds.watch(fighter)
	return sounds


func _note(node: Node) -> void:
	_created.append(String(node.name))
	if node is AudioStreamPlayer3D:
		var player := node as AudioStreamPlayer3D
		_buses.append(player.bus)
		_streams.append(player.stream)


# The kinds fighter shows in state, the state put on it by hand.
func _kinds(state: FighterState) -> Array[TokenSounds.Kind]:
	_fighter.state = state
	var kinds: Array[TokenSounds.Kind] = []
	for event: TokenSounds.Event in TokenSounds.shown_sounds(_fighter):
		kinds.append(event.kind)
	return kinds


func _one_event(state: FighterState) -> TokenSounds.Event:
	_fighter.state = state
	var shown := TokenSounds.shown_sounds(_fighter)
	assert_int(shown.size()).override_failure_message("%d events" % shown.size()).is_equal(1)
	return shown[0] if shown.size() == 1 else null


static func _acting(action: FighterState.Action, move: StringName, since: int) -> FighterState:
	var state := FighterState.new()
	state.action = action
	state.action_move = move
	state.action_since = since
	return state


func test_a_match_has_token_sounds_that_play_nothing_without_a_screen() -> void:
	await _start()
	assert_object(_match.token_sounds).is_not_null()
	assert_object(_match.token_sounds.get_parent()).is_same(_match)
	assert_object(_match.token_sounds.sounds).override_failure_message("headless, no sounds") \
			.is_null()
	_stand(STAND_TICKS)
	_fighter.input.press_light_attack()
	var light: AttackConfig = _match.combat.attacks[LIGHT]
	_stand(light.windup_ticks + light.active_ticks + 1)
	# The light's windup and its swing, presented and counted, and no player anywhere.
	assert_int(_match.token_sounds.presented).is_equal(2)
	assert_int(_match.token_sounds.events).is_equal(2)
	assert_int(_match.find_children("*", "AudioStreamPlayer3D", true, false).size()).is_equal(0)
	assert_int(_match.find_children("*", "AudioStreamPlayer", true, false).size()).is_equal(0)
	assert_int(_match.token_sounds.get_child_count()).is_equal(0)


# Each state of the table, at rest or in a phase with no sound, shows nothing.
func test_states_with_no_sound_show_nothing() -> void:
	await _start()
	assert_int(_kinds(FighterState.new()).size()).is_equal(0)
	for action: FighterState.Action in [
		FighterState.Action.RECOVERY,
		FighterState.Action.HITSTUN,
		FighterState.Action.BLOCKSTUN,
		FighterState.Action.PARRIED,
		FighterState.Action.GRABBING,
		FighterState.Action.GRABBED,
	]:
		var kinds := _kinds(_acting(action, LIGHT, AT))
		assert_int(kinds.size()).override_failure_message("action %d" % action).is_equal(0)


# visual-e-audio.md, "Os três canais por estado": the windups of the light ("Whoosh" curto), of the
# charged (Som longo, subindo) and of the guard break (Um pisão), each by the tick it began; the
# strike that descends is a light ("O golpe que desce na tela").
func test_each_windup_shows_its_own_sound_by_the_tick_it_began() -> void:
	await _start()
	var moves: Dictionary[StringName, TokenSounds.Kind] = {
		LIGHT: TokenSounds.Kind.LIGHT_WINDUP,
		AIR_LIGHT: TokenSounds.Kind.LIGHT_WINDUP,
		CHARGED: TokenSounds.Kind.CHARGED_WINDUP,
		GUARD_BREAK: TokenSounds.Kind.GUARD_BREAK_WINDUP,
	}
	for move: StringName in moves:
		var event := _one_event(_acting(FighterState.Action.WINDUP, move, AT))
		if event == null:
			continue
		assert_int(event.kind).override_failure_message(String(move)).is_equal(moves[move])
		assert_int(event.stamp).is_equal(AT)
		assert_int(event.shows).is_equal(AT)


# "Ativo, qualquer golpe": the "swish", by the tick the active began; the guard break's hand cuts no
# air, as it draws no arc.
func test_the_active_of_a_blade_shows_the_swish_and_the_hand_shows_none() -> void:
	await _start()
	for move: StringName in [LIGHT, AIR_LIGHT, CHARGED]:
		var event := _one_event(_acting(FighterState.Action.ACTIVE, move, AT))
		if event != null:
			assert_int(event.kind).is_equal(TokenSounds.Kind.SWING)
			assert_int(event.stamp).is_equal(AT)
	assert_int(_kinds(_acting(FighterState.Action.ACTIVE, GUARD_BREAK, AT)).size()).is_equal(0)


# "Bloqueio: um som baixo ao subir": the guard rising from rest, by the tick it began. A guard the
# core put back up after a blockstun, the button still held, never went down: no sound. The core
# tells which (Combat.guard_raised_from_rest, pinned by test/core/fighter/
# combat_guard_rise_test.gd); the state below is the guard it leaves on a blockstun's end at AT.
func test_the_guard_shows_its_sound_only_when_it_rises_from_rest() -> void:
	await _start()
	var rising := _one_event(_acting(FighterState.Action.BLOCK, &"", AT))
	if rising != null:
		assert_int(rising.kind).is_equal(TokenSounds.Kind.GUARD_RAISE)
		assert_int(rising.stamp).is_equal(AT)
	var kept := _acting(FighterState.Action.BLOCK, &"", AT - _match.combat.guard_raise_ticks)
	kept.stun_until_tick = AT
	assert_bool(Combat.guard_raised_from_rest(kept, _match.combat)).is_false()
	assert_int(_kinds(kept).size()).is_equal(0)


# "Parry: um toque" in the window, and "Finta: um estalo seco", each by the tick it began.
func test_the_parry_stance_and_the_feint_show_their_sounds() -> void:
	await _start()
	var stance := _one_event(_acting(FighterState.Action.PARRY, &"", AT))
	if stance != null:
		assert_int(stance.kind).is_equal(TokenSounds.Kind.PARRY_WINDOW)
		assert_int(stance.stamp).is_equal(AT)
	var feint := _one_event(_acting(FighterState.Action.FEINT, &"", AT))
	if feint != null:
		assert_int(feint.kind).is_equal(TokenSounds.Kind.FEINT)
		assert_int(feint.stamp).is_equal(AT)


# The impacts by their stamps, first shown when the cues show them (ManeuverCues.shown_events): the
# hit, the block, the parry and the grab on the tick after the contact, the tech on its own tick.
# Whoever was parried flashes too, but the "clang" is one clash: only whoever parried plays it.
func test_each_impact_shows_its_sound_by_its_stamp() -> void:
	await _start()
	var stamps: Array[Array] = [
		["hurt_tick", TokenSounds.Kind.HIT, AT + 1],
		["block_tick", TokenSounds.Kind.BLOCK, AT + 1],
		["parry_tick", TokenSounds.Kind.PARRY, AT + 1],
		["grabbed_tick", TokenSounds.Kind.GRAB, AT + 1],
		["tech_tick", TokenSounds.Kind.TECH, AT],
	]
	for row: Array in stamps:
		var field: String = row[0]
		var state := FighterState.new()
		state.set(field, AT)
		var event := _one_event(state)
		if event == null:
			continue
		assert_int(event.kind).override_failure_message(field).is_equal(row[1])
		assert_int(event.stamp).override_failure_message(field).is_equal(AT)
		assert_int(event.shows).override_failure_message(field).is_equal(row[2])
	var parried := FighterState.new()
	parried.parried_tick = AT
	assert_int(_kinds(parried).size()).is_equal(0)


# Every kind plays its sound of sounds_v0.tres; the hit plays the armor's muffled one while the
# state shows the windup of a move with armor that it landed in (visual-e-audio.md, "Armadura").
func test_each_kind_plays_its_sound_of_the_table() -> void:
	await _start()
	var sounds := _sounds_v0()
	var table: Dictionary[TokenSounds.Kind, SoundData] = {
		TokenSounds.Kind.LIGHT_WINDUP: sounds.light_windup,
		TokenSounds.Kind.CHARGED_WINDUP: sounds.charged_windup,
		TokenSounds.Kind.GUARD_BREAK_WINDUP: sounds.guard_break_windup,
		TokenSounds.Kind.SWING: sounds.swing,
		TokenSounds.Kind.GUARD_RAISE: sounds.guard_raise,
		TokenSounds.Kind.PARRY_WINDOW: sounds.parry_window,
		TokenSounds.Kind.FEINT: sounds.feint,
		TokenSounds.Kind.HIT: sounds.hit,
		TokenSounds.Kind.BLOCK: sounds.block,
		TokenSounds.Kind.PARRY: sounds.parry,
		TokenSounds.Kind.GRAB: sounds.grab,
		TokenSounds.Kind.TECH: sounds.tech,
	}
	assert_int(table.size()).is_equal(TokenSounds.Kind.size())
	_fighter.state = FighterState.new()
	for kind: TokenSounds.Kind in table:
		var sound := TokenSounds.sound_of(kind, _fighter, sounds)
		assert_object(sound).override_failure_message("kind %d" % kind).is_same(table[kind])
	var armored := _acting(FighterState.Action.WINDUP, CHARGED, AT)
	armored.hurt_tick = AT + 10
	_fighter.state = armored
	var hit := TokenSounds.sound_of(TokenSounds.Kind.HIT, _fighter, sounds)
	assert_object(hit).is_same(sounds.armor_hit)
	# A stamp older than the windup is a hit of before: the plain thud.
	armored.hurt_tick = AT - 10
	assert_object(TokenSounds.sound_of(TokenSounds.Kind.HIT, _fighter, sounds)).is_same(sounds.hit)


# Criterion 2: a light that lands plays its windup's "whoosh", the "swish" of its active and the
# target's "thud", each once and each on the "leitura" bus, with netfox told on every loop to run
# again the 6 ticks before the fresh one (the depth of 7), so the windup's tick, the active's and
# the contact's run up to 7 times each: once new and up to 6 times again (rede.md §4).
func test_a_light_plays_its_three_sounds_once_each_on_the_reading_bus() -> void:
	await _start()
	var target := await _add_target()
	var fighters: Array[Fighter] = [_fighter, target]
	var sounds := _playing(fighters)
	_stand(STAND_TICKS)
	NetworkRollback.before_loop.connect(_force_rollback)
	# The camera held so that the light goes where the body looked before the press (DEC-0057).
	var camera_yaw := _camera_for_swing(_fighter.state.facing_yaw)
	_fighter.input.press_light_attack()
	var light: AttackConfig = _match.combat.attacks[LIGHT]
	var swing := light.windup_ticks + light.active_ticks + light.recovery_ticks
	for _tick: int in swing + DEPTH:
		_fighter.input.sample_frame(Vector2.ZERO, camera_yaw)
		target.input.sample_frame(Vector2.ZERO, PI)
		NetfoxTicks.run_loop()
	NetworkRollback.before_loop.disconnect(_force_rollback)
	assert_int(target.state.health).override_failure_message("the light missed").is_equal(
		_match.combat.max_health - light.damage
	)
	var expected: Array[String] = ["LightWindupSound", "SwingSound", "HitSound"]
	assert_array(_created).is_equal(expected)
	assert_int(sounds.presented).is_equal(3)
	assert_int(sounds.events).is_equal(3)
	for bus: StringName in _buses:
		assert_str(String(bus)).is_equal(String(TokenSounds.BUS))
	var data := _sounds_v0()
	var streams: Array[AudioStream] = [data.light_windup.stream, data.swing.stream, data.hit.stream]
	assert_array(_streams).is_equal(streams)
	# The match's own sounds, headless, counted the same three and played none.
	assert_int(_match.token_sounds.presented).is_equal(3)
	assert_int(_match.token_sounds.events).is_equal(3)
	sounds.free()


# Criterion 2, the guard: holding the guard plays its rise once; the light it blocks plays the
# "tunk" once; after the blockstun, the button still held, the guard stays up and plays nothing
# again, through the rollback of 7 ticks on every loop.
func test_the_guard_plays_its_rise_once_and_a_blocked_light_its_tunk() -> void:
	await _start()
	var target := await _add_target()
	var fighters: Array[Fighter] = [_fighter, target]
	var sounds := _playing(fighters)
	NetworkRollback.before_loop.connect(_force_rollback)
	var guard_from := STAND_TICKS
	var press_at := guard_from + 20
	var blocked_by := FighterState.NEVER
	var camera_yaw := _camera_for_swing(_fighter.state.facing_yaw)
	for loop: int in 120:
		_fighter.input.sample_frame(Vector2.ZERO, camera_yaw)
		target.input.sample_frame(Vector2.ZERO, PI)
		target.input.hold_guard(loop >= guard_from)
		if loop == press_at:
			_fighter.input.press_light_attack()
		NetfoxTicks.run_loop()
		if target.state.block_tick != FighterState.NEVER and blocked_by == FighterState.NEVER:
			blocked_by = loop
	NetworkRollback.before_loop.disconnect(_force_rollback)
	assert_int(blocked_by).override_failure_message("the light was not blocked").is_not_equal(
		FighterState.NEVER
	)
	assert_int(target.state.action).override_failure_message("the guard did not stay up") \
			.is_equal(FighterState.Action.BLOCK)
	# The guard on screen is the one the core put back up after the blockstun, not a new rise.
	var put_back := "the guard was not put back up after the blockstun"
	assert_bool(Combat.guard_raised_from_rest(target.state, _match.combat)) \
			.override_failure_message(put_back).is_false()
	var expected: Array[String] = [
		"GuardRaiseSound",
		"LightWindupSound",
		"SwingSound",
		"BlockSound",
	]
	assert_array(_created).is_equal(expected)
	assert_int(sounds.presented).is_equal(4)
	assert_int(sounds.events).is_equal(4)
	sounds.free()


# DEC-0031 §1, "Carregado, preparação: Som longo, subindo": the charged's sound rises from its
# pitch_start on the windup's first tick to its pitch_end on the last, by the displayed tick, as the
# sword's pose does; on the cut, the active, it fades out over FADE_S and goes.
func test_the_charged_sound_rises_over_its_windup_and_fades_on_the_cut() -> void:
	await _start()
	var fighters: Array[Fighter] = [_fighter]
	var sounds := _playing(fighters)
	var data := _sounds_v0().charged_windup
	_stand(STAND_TICKS)
	_fighter.input.press_charged_attack()
	_stand(1)
	var rising := _only_sound(sounds, "ChargedWindupSound")
	if rising == null:
		sounds.free()
		return
	assert_float(rising.pitch_scale).is_equal_approx(data.pitch_start, HAIR)
	var charged: AttackConfig = _match.combat.attacks[CHARGED]
	var last := charged.windup_ticks - 1
	@warning_ignore("integer_division")
	var half := last / 2
	_stand(half)
	rising.advance(0.0)
	var share := float(half) / last
	assert_float(rising.pitch_scale).is_equal_approx(
		lerpf(data.pitch_start, data.pitch_end, share),
		HAIR,
	)
	_stand(last - half)
	rising.advance(0.0)
	assert_int(_fighter.state.action).is_equal(FighterState.Action.WINDUP)
	assert_float(rising.pitch_scale).is_equal_approx(data.pitch_end, HAIR)
	assert_bool(rising.fading()).is_false()
	_stand(1)
	assert_int(_fighter.state.action).is_equal(FighterState.Action.ACTIVE)
	rising.advance(0.0)
	assert_bool(rising.fading()).is_true()
	rising.advance(TokenSounds.FADE_S)
	assert_bool(rising.is_queued_for_deletion()).is_true()
	var expected: Array[String] = ["ChargedWindupSound", "SwingSound"]
	assert_array(_created).is_equal(expected)
	sounds.free()


# The feint cuts the charged's windup: its long sound fades, and the feint's dry snap plays once.
func test_a_feint_fades_the_long_sound_and_plays_its_snap() -> void:
	await _start()
	var fighters: Array[Fighter] = [_fighter]
	var sounds := _playing(fighters)
	_stand(STAND_TICKS)
	_fighter.input.press_charged_attack()
	_stand(1)
	var rising := _only_sound(sounds, "ChargedWindupSound")
	_stand(5)
	_fighter.input.press_guard()
	_stand(1)
	assert_int(_fighter.state.action).override_failure_message("no feint").is_equal(
		FighterState.Action.FEINT
	)
	if rising != null:
		rising.advance(0.0)
		assert_bool(rising.fading()).is_true()
	var expected: Array[String] = ["ChargedWindupSound", "FeintSound"]
	assert_array(_created).is_equal(expected)
	assert_int(sounds.presented).is_equal(2)
	sounds.free()


# A fighter forgotten plays nothing more.
func test_a_forgotten_fighter_plays_nothing() -> void:
	await _start()
	var fighters: Array[Fighter] = [_fighter]
	var sounds := _playing(fighters)
	sounds.forget(_fighter)
	_stand(STAND_TICKS)
	_fighter.input.press_light_attack()
	_stand(2)
	assert_int(sounds.presented).is_equal(0)
	assert_int(_created.size()).is_equal(0)
	sounds.free()


# The one player named name among the children of sounds; null, with the case failed, otherwise.
func _only_sound(sounds: TokenSounds, sound_name: String) -> TokenSounds.Sound:
	var found := sounds.find_children(sound_name, "", false, false)
	assert_int(found.size()).override_failure_message("%d %s" % [found.size(), sound_name]) \
			.is_equal(1)
	if found.size() != 1 or not (found[0] is TokenSounds.Sound):
		return null
	return found[0] as TokenSounds.Sound


# The camera's yaw that sends a swing of the match's fighters along `swing` (combate.md, "A espada
# na mira"; DEC-0057): the swing turns asin(shoulder / convergence) to the right of the camera.
func _camera_for_swing(swing: float) -> float:
	var convergence := _match.combat.attacks[LIGHT].aim_convergence
	return swing + asin(_match.config.aim_side / convergence)
