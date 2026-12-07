# Criteria 1 to 3 of TASK-10.2: the HUD shows the stamina as a bar and a number, and the mode as
# text, computed from the fighter's state and the tick, never from a timer (DEC-0031 §2); and from
# criterion 7 of TASK-10.4, the dash's cooldown as an arc with the tenths of a second left; below
# the cost of the double jump the number gains an underline, a shape and not a colour; its look
# comes from the one Theme and its words from translation keys (DEC-0031 §8); and a PC without a
# screen never makes one. TASK-10.6 adds the grapple's cooldown row and the reticle with its dot
# (visual-e-audio.md, "O gancho na tela"). TASK-12.1 adds the two health bars at the top, the
# followed fighter's on the left and the other's on the right (visual-e-audio.md, "O leve na
# tela"). The tests run headless, as the gate does, so they drive
# the HUD by hand with the tick they choose, the call its _process makes with netfox's tick on
# every frame.
extends GdUnitTestSuite

const NetfoxTicks := preload("res://test/support/netfox_ticks.gd")
const MATCH_SCENE := preload("res://match/match.tscn")
const AimAt := preload("res://test/support/aim_at.gd")
const ShoulderNumbers := preload("res://test/support/shoulder_numbers.gd")

## px at the 1920 x 1080 base: the full bar (visual-e-audio.md, "O HUD"; TASK-10.2).
const FULL_BAR := Vector2(300, 12)
const GAME_THEME := "res://ui/theme/game_theme.tres"
const HAIR := 1e-4
## Any tick far from the start of netfox's clock: the stamina reads only the gap to the stamp.
const SPENT_AT := 5000
## Points left after the spend in the tests that read a bar mid-way.
const LEFT_AFTER_SPEND := 37.0
## The contact of the grab in the tests of the tech's call, any tick far from the clock's start.
const GRABBED_AT := 5000
## combate.md, "O agarrão" and "O tech": the tech counts from the contact + 1 to the contact + 23;
## the hold ends on the contact + 24, and without the tech the stun on the contact + 76.
const HOLD_END := 24
const VICTIM_FREE := 76
const GUARD_BREAK_ACTION := &"guard_break"

var _match: Match
var _fighter: Fighter
var _locale_before := ""
var _window_before := Vector2i.ZERO
# The guard break's keys before a test remapped them, put back after it.
var _guard_break_before: Array[InputEvent] = []
var _guard_break_saved := false


func before_test() -> void:
	NetfoxTicks.reset()
	_locale_before = TranslationServer.get_locale()
	var node := MATCH_SCENE.instantiate()
	assert(node is Match, "match.tscn must have a Match at its root")
	_match = auto_free(node)
	# The shoulder's numbers, which the cases of the ring pushed by a wall and of the corner are
	# built on: the default until TASK-12.16 (F-222). The centered default has its own suite
	# (test/ui/hud_centered_camera_test.gd).
	ShoulderNumbers.give(_match)
	add_child(_match)
	# No tick runs here: the tests set the state by hand and pick the tick.
	_fighter = _match.spawn_fighter(0, multiplayer.get_unique_id())


func after_test() -> void:
	TranslationServer.set_locale(_locale_before)
	if _guard_break_saved:
		InputMap.action_erase_events(GUARD_BREAK_ACTION)
		for event: InputEvent in _guard_break_before:
			InputMap.action_add_event(GUARD_BREAK_ACTION, event)
		_guard_break_saved = false
	if _window_before != Vector2i.ZERO:
		get_tree().root.size = _window_before
		_window_before = Vector2i.ZERO
	get_tree().root.content_scale_factor = 1.0
	NetfoxTicks.reset()


func _hud() -> Hud:
	var hud: Hud = auto_free(Hud.new())
	add_child(hud)
	hud.follow(_fighter, _match.config)
	return hud


# The fighter's bar right after a spend at SPENT_AT that left points in it.
func _spent(points: float) -> void:
	_fighter.state.stamina_at_spend = points
	_fighter.state.stamina_spent_tick = SPENT_AT


func _expected_width(points: float) -> float:
	return FULL_BAR.x * points / _match.config.stamina_max


func test_a_fighter_that_never_spent_shows_a_full_bar_on_the_ground() -> void:
	var hud := _hud()
	hud.show_at(SPENT_AT)
	assert_float(hud.bar_width()).is_equal_approx(FULL_BAR.x, HAIR)
	assert_str(hud.shown_number()).is_equal(str(int(_match.config.stamina_max)))
	assert_bool(hud.shows_low_mark()).is_false()
	assert_str(hud.shown_mode_key()).is_equal(GameText.HUD_MODE_GROUND)


# The bar holds still through the wait, then regains on every tick, as Stamina.at says; the HUD
# only reads the stamp, so the same tick shows the same bar whatever came before, as after a
# rollback, and nothing counts on its own between two frames.
func test_after_a_spend_the_bar_and_the_number_follow_the_stamp() -> void:
	var config := _match.config
	_spent(LEFT_AFTER_SPEND)
	_fighter.state.mode = FighterState.Mode.AIR
	var hud := _hud()
	var end_of_wait := SPENT_AT + config.stamina_wait_ticks
	for tick: int in [SPENT_AT, end_of_wait]:
		hud.show_at(tick)
		assert_float(hud.bar_width()).is_equal_approx(_expected_width(LEFT_AFTER_SPEND), HAIR)
		assert_str(hud.shown_number()).is_equal("37")
	assert_str(hud.shown_mode_key()).is_equal(GameText.HUD_MODE_AIR)

	var regen_ticks := 20
	var regained := LEFT_AFTER_SPEND + regen_ticks * config.stamina_regen_per_tick
	hud.show_at(end_of_wait + regen_ticks)
	assert_float(hud.bar_width()).is_equal_approx(_expected_width(regained), HAIR)
	assert_str(hud.shown_number()).is_equal(str(floori(regained)))
	assert_float(hud.bar_width()).is_greater(_expected_width(LEFT_AFTER_SPEND))

	# Back to a tick inside the wait, as a rollback would show: the bar of that tick again.
	hud.show_at(SPENT_AT + 1)
	assert_float(hud.bar_width()).is_equal_approx(_expected_width(LEFT_AFTER_SPEND), HAIR)

	# Long after, the bar is full and never wider than full.
	hud.show_at(SPENT_AT + 100 * config.tickrate)
	assert_float(hud.bar_width()).is_equal_approx(FULL_BAR.x, HAIR)
	assert_str(hud.shown_number()).is_equal(str(int(config.stamina_max)))


func test_below_the_double_jump_cost_the_number_gains_an_underline() -> void:
	var cost := _match.config.double_jump_cost
	var hud := _hud()

	# Exactly the cost: the double jump can still be paid, so no mark.
	_spent(cost)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_low_mark()).is_false()
	assert_str(hud.shown_number()).is_equal(str(int(cost)))

	# Half a point below it: the mark, and the number rounds down, so it reads below the cost too.
	_spent(cost - 0.5)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_low_mark()).is_true()
	assert_str(hud.shown_number()).is_equal(str(int(cost) - 1))

	# Empty: the mark and an empty bar.
	_spent(0.0)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_low_mark()).is_true()
	assert_float(hud.bar_width()).is_equal_approx(0.0, HAIR)
	assert_str(hud.shown_number()).is_equal("0")

	# Regained past the cost after the wait: the mark goes away by itself.
	var config := _match.config
	var ticks_to_cost := ceili(cost / config.stamina_regen_per_tick)
	hud.show_at(SPENT_AT + config.stamina_wait_ticks + ticks_to_cost)
	assert_bool(hud.shows_low_mark()).is_false()


# Criterion 3: the mode is shown by a key with a message in both languages, for every mode.
func test_every_mode_shows_a_key_of_game_text() -> void:
	var hud := _hud()
	var shown: Array[StringName] = []
	for mode: int in FighterState.Mode.values():
		_fighter.state.mode = mode as FighterState.Mode
		hud.show_at(SPENT_AT)
		var key := hud.shown_mode_key()
		var failure := "mode %d shows %s, not a key of GameText.KEYS" % [mode, key]
		assert_bool(GameText.KEYS.has(key)).override_failure_message(failure).is_true()
		assert_bool(shown.has(key)).override_failure_message("two modes show %s" % key).is_false()
		shown.append(key)


# Criterion 2: the project's Theme is the game's, every class the HUD's nodes take is in it, and
# no Control of the HUD or of the status line carries a theme, a font, a size or a colour of its
# own.
func test_the_hud_and_the_status_line_take_everything_from_the_one_theme() -> void:
	var project_theme := ThemeDB.get_project_theme()
	assert_object(project_theme).is_not_null()
	assert_str(project_theme.resource_path).is_equal(GAME_THEME)
	var hud := _hud()
	var status: StatusMessage = auto_free(StatusMessage.new())
	add_child(status)
	var controls: Array[Control] = []
	for layer: CanvasLayer in [hud, status]:
		for node: Node in layer.find_children("*", "Control", true, false):
			assert(node is Control, "find_children by Control returns Controls")
			controls.append(node as Control)
	assert_int(controls.size()).is_greater(1)
	for control: Control in controls:
		var where := "%s in %s" % [control.name, control.get_parent().name]
		assert_object(control.theme) \
				.override_failure_message("%s has its own Theme" % where) \
				.is_null()
		var own := (
			control.has_theme_font_override(&"font")
			or control.has_theme_font_size_override(&"font_size")
			or control.has_theme_color_override(&"font_color")
			or control.has_theme_color_override(&"font_outline_color")
			or control.has_theme_constant_override(&"outline_size")
			or control.has_theme_stylebox_override(&"panel")
		)
		var failure := "%s sets a font, a size or a colour of its own" % where
		assert_bool(own).override_failure_message(failure).is_false()
		var variation := control.theme_type_variation
		if not variation.is_empty():
			var missing := "%s takes %s, which game_theme.tres lacks" % [where, variation]
			var known := project_theme.get_type_variation_list(control.get_class()).has(variation)
			assert_bool(known).override_failure_message(missing).is_true()
		if control is Label:
			var label := control as Label
			var size := label.get_theme_font_size(&"font_size")
			assert_int(size).is_equal(project_theme.default_font_size)


# Criterion 1: the dedicated server and every headless run have no screen, so watch() gives the
# fighter a camera and no HUD.
func test_without_a_screen_watch_creates_no_hud() -> void:
	assert_str(DisplayServer.get_name()).is_equal("headless")
	assert_bool(Match.has_screen()).is_false()
	_match.watch(_fighter)
	assert_object(_match.camera_rig).is_not_null()
	assert_object(_match.hud).is_null()
	# Nor the options screen, created with the HUD (TASK-10.9).
	assert_object(_match.options_screen).is_null()
	for node: Node in _match.find_children("*", "CanvasLayer", true, false):
		assert_bool(node is Hud).override_failure_message("a Hud under the Match").is_false()
		var screen := node is OptionsScreen
		assert_bool(screen).override_failure_message("an options screen under the Match").is_false()


# Criterion 7 of TASK-10.4: from the dash's start until the next may start, 200 ms of dash and
# 400 ms of cooldown (movimento.md, "Dash": "Recarga"), the arc shrinks from the full circle and
# the text counts the tenths of a second left, rounded up, in the decimals of each language; both
# come from the stamp and the tick, so an earlier tick shows its own value again, as after a
# rollback, and nothing shows before the first dash or once the next is ready.
func test_the_dash_cooldown_shows_as_an_arc_with_the_tenths_left() -> void:
	GameText.install()
	TranslationServer.set_locale("en")
	var config := _match.config
	var period := config.dash_ticks + config.dash_cooldown_ticks
	var hud := _hud()
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_dash_cooldown()).override_failure_message("before any dash").is_false()

	_fighter.state.dash_tick = SPENT_AT
	_fighter.state.mode = FighterState.Mode.DASH
	var cases: Dictionary[int, String] = {
		0: "0.6 s", # 36 ticks at 60: 600 ms
		1: "0.6 s", # 35 ticks: 583 ms, rounded up
		12: "0.4 s", # the dash is over, 24 ticks of cooldown left
		30: "0.1 s", # 6 ticks: 100 ms
		period - 1: "0.1 s", # 1 tick: 17 ms, still waiting
	}
	for after: int in cases:
		hud.show_at(SPENT_AT + after)
		var where := "%d ticks after the dash" % after
		assert_bool(hud.shows_dash_cooldown()).override_failure_message(where).is_true()
		assert_str(hud.shown_dash_cooldown()).override_failure_message(where).is_equal(cases[after])
		var share := float(period - after) / period
		assert_float(hud.dash_cooldown_share()).is_equal_approx(share, HAIR)
	TranslationServer.set_locale("pt_BR")
	hud.show_at(SPENT_AT + 12)
	assert_str(hud.shown_dash_cooldown()).is_equal("0,4 s")

	# Ready on the tick the next dash may start, and after it.
	_fighter.state.mode = FighterState.Mode.GROUND
	for after: int in [period, period + 100]:
		hud.show_at(SPENT_AT + after)
		assert_bool(hud.shows_dash_cooldown()).is_false()
	# Back to a tick of the cooldown, as a rollback would show it.
	hud.show_at(SPENT_AT + 30)
	assert_bool(hud.shows_dash_cooldown()).is_true()
	assert_str(hud.shown_dash_cooldown()).is_equal("0,1 s")


# Criterion 9 of TASK-10.6 (visual-e-audio.md, "O gancho na tela"): the grapple's row sits above
# the dash's, with the same ring and "Gancho 5,9 s", the tenths left rounded up, from the release
# to the next legal fire, 6 s (movimento.md, "Gancho": "Recarga"); all from the stamp and the
# tick, so an earlier tick shows its own value again, as after a rollback.
func test_the_grapple_cooldown_shows_above_the_dash_with_its_ring_and_the_tenths_left() -> void:
	GameText.install()
	TranslationServer.set_locale("pt_BR")
	var config := _match.config
	var cooldown := config.grapple_cooldown_ticks
	var hud := _hud()
	var rows := hud.row_names()
	assert_int(rows.find("GrappleRow")).is_equal(0)
	assert_int(rows.find("DashRow")).is_equal(1)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_grapple_cooldown()).override_failure_message("before any release") \
			.is_false()

	_fighter.state.grapple_end_tick = SPENT_AT
	var cases: Dictionary[int, String] = {
		0: "Gancho 6,0 s", # 360 ticks at 60: 6 s
		1: "Gancho 6,0 s", # 359 ticks: 5,983 s, rounded up
		6: "Gancho 5,9 s", # 354 ticks: 5,9 s
		cooldown - 1: "Gancho 0,1 s", # 1 tick: 17 ms, still waiting
	}
	for after: int in cases:
		hud.show_at(SPENT_AT + after)
		var where := "%d ticks after the release" % after
		assert_bool(hud.shows_grapple_cooldown()).override_failure_message(where).is_true()
		assert_str(hud.shown_grapple_cooldown()).override_failure_message(where).is_equal(
			cases[after]
		)
		var share := float(cooldown - after) / cooldown
		assert_float(hud.grapple_cooldown_share()).is_equal_approx(share, HAIR)
		assert_bool(hud.shows_dash_cooldown()).override_failure_message("the dash's row").is_false()
	TranslationServer.set_locale("en")
	hud.show_at(SPENT_AT + 6)
	assert_str(hud.shown_grapple_cooldown()).is_equal("Grapple 5.9 s")

	# Ready on the tick the next grapple may fire, and after it.
	for after: int in [cooldown, cooldown + 100]:
		hud.show_at(SPENT_AT + after)
		assert_bool(hud.shows_grapple_cooldown()).is_false()
	# Back to a tick of the cooldown, as a rollback would show it.
	hud.show_at(SPENT_AT + 6)
	assert_bool(hud.shows_grapple_cooldown()).is_true()


# TASK-12.1 (visual-e-audio.md, "O leve na tela"): at the top, the followed fighter's health on the
# left and the first other fighter's on the right, each a bar and its number, read from the
# displayed state on every frame: a hit of 12 shows 88 and a bar 88 % full, and the refill to 100
# shows full again. Before show_health(), and with no other fighter, the bars that have nothing to
# show stay hidden.
func test_the_two_health_bars_show_each_fighters_health_at_the_top() -> void:
	var hud := _hud()
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_own_health()).override_failure_message("before show_health").is_false()
	assert_bool(hud.shows_other_health()).is_false()
	hud.show_health(_match.combat, _match.fighters)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_own_health()).is_true()
	assert_bool(hud.shows_other_health()).override_failure_message("alone in the match").is_false()
	assert_str(hud.shown_own_health()).is_equal("100")
	assert_float(hud.own_health_width()).is_equal_approx(Hud.HEALTH_BAR_SIZE.x, HAIR)

	# The dummy spawns after the HUD: the match's own list brings it in.
	var dummy := _match.spawn_fighter(Match.DUMMY_SLOT, multiplayer.get_unique_id())
	assert_object(hud.rival()).is_same(dummy)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_other_health()).is_true()
	assert_str(hud.shown_other_health()).is_equal("100")

	# A hit of 12 on the dummy: 88 on the right, the left untouched.
	dummy.state.health = 88
	hud.show_at(SPENT_AT)
	assert_str(hud.shown_other_health()).is_equal("88")
	assert_float(hud.other_health_width()).is_equal_approx(Hud.HEALTH_BAR_SIZE.x * 0.88, HAIR)
	assert_str(hud.shown_own_health()).is_equal("100")

	# The floor of 0 and the refill, as the state says them.
	dummy.state.health = 0
	hud.show_at(SPENT_AT)
	assert_str(hud.shown_other_health()).is_equal("0")
	assert_float(hud.other_health_width()).is_equal_approx(0.0, HAIR)
	dummy.state.health = 100
	_fighter.state.health = 76
	hud.show_at(SPENT_AT)
	assert_str(hud.shown_other_health()).is_equal("100")
	assert_str(hud.shown_own_health()).is_equal("76")

	# Both bars sit in the top half of the screen, the own one left of the other, once the
	# containers have laid them out.
	await get_tree().process_frame
	var own := hud.get_node(^"HealthFrame/HealthRow/OwnHealth")
	var other := hud.get_node(^"HealthFrame/HealthRow/OtherHealth")
	assert(own is Control and other is Control, "the health bars are Controls")
	var own_rect := (own as Control).get_global_rect()
	var other_rect := (other as Control).get_global_rect()
	var screen := hud.get_viewport().get_visible_rect()
	assert_float(own_rect.position.x).is_less(other_rect.position.x)
	assert_float(own_rect.end.y).is_less(screen.size.y / 2.0)


# The target of the reticle: a wall of the test's own in the arena's empty south-east, 16 m wide
# and 10 m tall, its face looking south at z = 12. TASK-10.7 moved it, and the points below with
# it, 8 m north of z = 20: 27 m south of z = 20 stood at z = 47, outside the border's inner face at
# z = 40, where the ray met BordaSul's outer face first (movimento.md, "Métricas de nível": "A
# borda").
const TARGET_FACE_Z := 12.0
const TARGET_POINT := Vector3(28, 4, 12)
# Where the fighter stands: 12 m south of the face, 3 m less than the range would allow and far
# more than the minimum; 27 m south, beyond the 25 m of the ray, still inside the border; 1,5 m
# south, nearer than 3 m.
const BEFORE_THE_TARGET := Vector3(28, 0, 24)
const BEYOND_THE_RANGE := Vector3(28, 0, 39)
const TOO_NEAR := Vector3(28, 0, 13.5)


func _add_target() -> void:
	var wall := StaticBody3D.new()
	wall.name = "AlvoDaMira"
	wall.position = Vector3(TARGET_POINT.x, 5, TARGET_FACE_Z - 0.5)
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(16, 10, 1)
	collision.shape = box
	wall.add_child(collision)
	_match.arena.add_child(wall)


# Turns the camera so the aim's ray, leaving the fighter's point O, goes through point (DEC-0045 §2;
# test/support/aim_at.gd).
func _aim(camera: CameraRig, point: Vector3) -> void:
	var feet := _fighter.global_position
	camera.yaw = AimAt.yaw_to(feet, point, _match.config)
	camera.pitch = AimAt.pitch_to(feet, point, _match.config)


# The reticle (visual-e-audio.md, "O gancho na tela"): a 24 px ring that gains its dot when the Q
# would hook now: the screen's own ray, from the displayed point O along the camera the Match gave,
# finds the world from 3 to 25 m of O, and the grapple can fire by the core's rule, out of the
# dash, with no cable in the air and the cooldown over. The ray never touches the state.
func test_the_reticle_gains_its_dot_when_the_q_would_hook_now() -> void:
	_add_target()
	_fighter.position = BEFORE_THE_TARGET
	var camera := _match.watch(_fighter)
	# The wall and the body join the physics space on the next physics step.
	await get_tree().physics_frame
	var hud: Hud = auto_free(Hud.new())
	add_child(hud)
	hud.follow(_fighter, _match.config, camera)
	var reticle_node := hud.get_node(^"Reticle")
	assert(reticle_node is Control, "the reticle is a Control")
	var reticle := reticle_node as Control
	assert_float(reticle.anchor_left).is_equal(0.5)
	assert_float(reticle.anchor_top).is_equal(0.5)
	assert_vector(reticle.size).is_equal(Hud.RETICLE_SIZE)
	assert_vector(Hud.RETICLE_SIZE).is_equal(Vector2(24, 24))
	var state_before := _fighter.state.copy()

	_aim(camera, TARGET_POINT)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("aimed at the wall").is_true()

	camera.pitch = deg_to_rad(80.0)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("aimed at the sky").is_false()

	_aim(camera, TARGET_POINT)
	var cooldown := _match.config.grapple_cooldown_ticks
	_fighter.state.grapple_end_tick = SPENT_AT
	hud.show_at(SPENT_AT + cooldown - 1)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("in the cooldown").is_false()
	hud.show_at(SPENT_AT + cooldown)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("the cooldown over").is_true()

	_fighter.state.grapple_fired_tick = SPENT_AT + cooldown
	hud.show_at(SPENT_AT + cooldown + 1)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("with a cable out").is_false()
	_fighter.state.grapple_fired_tick = FighterState.NEVER
	_fighter.state.mode = FighterState.Mode.DASH
	hud.show_at(SPENT_AT + cooldown + 1)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("in the dash").is_false()
	_fighter.state.mode = FighterState.Mode.GROUND
	hud.show_at(SPENT_AT + cooldown + 1)
	assert_bool(hud.shows_reticle_dot()).is_true()

	_fighter.position = BEYOND_THE_RANGE
	_aim(camera, TARGET_POINT)
	hud.show_at(SPENT_AT + cooldown + 1)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("beyond 25 m").is_false()
	_fighter.position = TOO_NEAR
	_aim(camera, Vector3(TARGET_POINT.x, _match.config.aim_height, TARGET_FACE_Z))
	hud.show_at(SPENT_AT + cooldown + 1)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("nearer than 3 m").is_false()

	# The ray of the screen never wrote the state.
	assert_int(_fighter.state.buffered_tick).is_equal(state_before.buffered_tick)
	assert_vector(_fighter.state.grapple_point).is_equal(state_before.grapple_point)
	assert_int(_fighter.state.grapple_fired_tick).is_equal(state_before.grapple_fired_tick)

	# Without a camera there is no aim, so no dot.
	_fighter.position = BEFORE_THE_TARGET
	hud.follow(_fighter, _match.config)
	hud.show_at(SPENT_AT + cooldown + 1)
	assert_bool(hud.shows_reticle_dot()).is_false()


# A wall to the right of the fighter standing before the target, behind it, along the camera's
# arm: its face 0,6 m right of the feet, from 1 m behind them to 8 m, 4 m tall. The arm stays free
# and the shoulder stops 0,3 m before the face, about 0,73 m left of the free camera, so the aim's
# ray from O shows right of the screen's centre. Behind the body, it is out of both rays' paths.
const RIGHT_WALL_CENTRE := Vector3(29.1, 2, 28.5)
const RIGHT_WALL_SIZE := Vector3(1, 4, 7)
# The corner: a fin 0,2 m thick on the shoulder's line to the target, from z = 16 to 22, that the
# ray from O, 0,8 m to the right at the body and closing in on the point, passes beside.
const FIN_CENTRE := Vector3(28, 2.5, 19)
const FIN_SIZE := Vector3(0.2, 5, 6)
## px at the base: the ring's centre is within a pixel of where it should be.
const PIXEL := 1.0


func _add_box(box_name: String, centre: Vector3, size: Vector3) -> void:
	var wall := StaticBody3D.new()
	wall.name = box_name
	wall.position = centre
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collision.shape = box
	wall.add_child(collision)
	_match.arena.add_child(wall)


# The HUD of the fighter standing before the target, with the camera the Match gave it, once the
# walls and the body joined the physics space.
func _hud_before_the_target() -> Hud:
	_add_target()
	_fighter.position = BEFORE_THE_TARGET
	var camera := _match.watch(_fighter)
	await get_tree().physics_frame
	var hud: Hud = auto_free(Hud.new())
	add_child(hud)
	hud.follow(_fighter, _match.config, camera)
	return hud


# The camera follows the aim: the rig turns in its _process and the two arms reach their ends in
# the physics step that comes after.
func _settle() -> void:
	await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().process_frame


# The ring's centre, in the HUD's pixels.
func _ring_centre(hud: Hud) -> Vector2:
	var node := hud.get_node(^"Reticle")
	assert(node is Control, "the reticle is a Control")
	var ring := node as Control
	return ring.position + ring.size / 2.0


# The centre of the screen, in the HUD's pixels: the viewport's visible rect, the 1920 x 1080 base
# with the canvas_items stretch, whatever the window (project.godot).
func _screen_centre(hud: Hud) -> Vector2:
	return hud.get_viewport().get_visible_rect().size / 2.0


func _assert_near(found: Vector2, expected: Vector2, why: String) -> void:
	var message := "%s: the ring at %s, expected %s" % [why, found, expected]
	assert_float(found.distance_to(expected)).override_failure_message(message).is_less_equal(PIXEL)


# Criterion 1 of TASK-10.11: with the camera free, the ring sits at the screen's centre, within a
# pixel, and that is where the camera sees the point the aim's ray finds: the centre of the screen
# shows the point the ray will find (DEC-0045 §2 and §4).
func test_with_the_camera_free_the_ring_sits_at_the_screens_centre_on_the_rays_point() -> void:
	var hud := await _hud_before_the_target()
	var camera := _match.camera_rig
	_aim(camera, TARGET_POINT)
	await _settle()
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("aimed at the wall").is_true()
	var ring := _ring_centre(hud)
	_assert_near(ring, _screen_centre(hud), "the camera free")
	_assert_near(ring, camera.camera.unproject_position(TARGET_POINT), "the ray's point")


# Criterion 6 of TASK-10.11: a wall to the right of the body pushes the shoulder in, the camera
# slides toward the centre, and the ring follows the ray instead of the centre: it sits where the
# camera sees the ray's point, more than 10 px right of the centre and level with it, and the dot
# still says the Q would hook (DEC-0045 §4: the ray always leaves O).
func test_when_a_wall_pushes_the_camera_in_the_ring_follows_the_ray() -> void:
	var hud := await _hud_before_the_target()
	_add_box("ParedeDaDireita", RIGHT_WALL_CENTRE, RIGHT_WALL_SIZE)
	var camera := _match.camera_rig
	_aim(camera, TARGET_POINT)
	await _settle()
	hud.show_at(SPENT_AT)
	var data := _match.camera_data
	var view := Basis(Vector3.UP, camera.yaw) * Basis(Vector3.RIGHT, camera.pitch)
	var pivot := _fighter.global_position + Vector3.UP * data.pivot_height_m
	var free_camera := pivot + view * Vector3(data.shoulder_m, 0, data.distance_m)
	var pushed := (free_camera - camera.camera.global_position).dot(view.x)
	var message := "the shoulder slid %.3f m toward the centre" % pushed
	assert_float(pushed).override_failure_message(message).is_greater(0.5)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("aimed at the wall").is_true()
	var ring := _ring_centre(hud)
	_assert_near(ring, camera.camera.unproject_position(TARGET_POINT), "pushed, the ray's point")
	var centre := _screen_centre(hud)
	var right := "the ring is %.1f px right of the centre" % (ring.x - centre.x)
	print("Reticle, a wall at the right: the shoulder slid %.3f m, %s" % [pushed, right])
	assert_float(ring.x - centre.x).override_failure_message(right).is_greater(10.0)
	assert_float(absf(ring.y - centre.y)).is_less_equal(PIXEL)


# Criterion 5 of TASK-10.11: a point the shoulder does not see is no point. The ray from O finds the
# target, but the fin stands between the shoulder and it, so the ring shows no dot: the reticle
# never promises a hook the rule refuses (DEC-0045 §3).
func test_on_a_corner_the_shoulder_does_not_see_the_ring_shows_no_dot() -> void:
	var hud := await _hud_before_the_target()
	_add_box("Quina", FIN_CENTRE, FIN_SIZE)
	await get_tree().physics_frame
	var camera := _match.camera_rig
	_aim(camera, TARGET_POINT)
	var config := _match.config
	var feet := _fighter.global_position
	var origin := Movement.aim_origin(feet, camera.yaw, config)
	var reach := Aim.direction(camera.yaw, camera.pitch) * config.grapple_range
	var query := PhysicsRayQueryParameters3D.create(
		origin,
		origin + reach,
		PhysicsLayers.WORLD,
		[_fighter.get_rid()],
	)
	var first := _fighter.get_world_3d().direct_space_state.intersect_ray(query)
	assert_bool(first.is_empty()).override_failure_message("the ray from O found nothing") \
			.is_false()
	if not first.is_empty():
		var point: Vector3 = first["position"]
		assert_vector(point).is_equal_approx(TARGET_POINT, Vector3.ONE * 1e-3)
	hud.show_at(SPENT_AT)
	assert_bool(hud.shows_reticle_dot()).override_failure_message("the corner showed a dot") \
			.is_false()


# Criterion 2 of TASK-10.9: the interface's scale, from 0.8 to 1.5 (DEC-0031 §8), multiplies the
# whole HUD, and on a 1080p window, with the camera free, the ring still sits at the screen's
# centre within a pixel, on the ray's point, and the bar and both cooldown rows stay inside the
# screen. With the canvas_items stretch the scale shrinks or grows the visible rect, the HUD's own
# pixels, and unproject_position answers in that rect too, so the reticle needs no conversion.
func test_at_every_scale_the_ring_stays_centred_and_the_rows_inside_the_screen(
	factor: float,
	_test_parameters := [[0.8], [1.0], [1.5]],
) -> void:
	_window_before = get_tree().root.size
	get_tree().root.size = Vector2i(1920, 1080)
	get_tree().root.content_scale_factor = factor
	var hud := await _hud_before_the_target()
	var camera := _match.camera_rig
	_aim(camera, TARGET_POINT)
	# Both cooldowns showing: their rows at full width.
	_fighter.state.dash_tick = SPENT_AT
	_fighter.state.grapple_end_tick = SPENT_AT
	await _settle()
	hud.show_at(SPENT_AT + 1)
	assert_bool(hud.shows_dash_cooldown()).is_true()
	assert_bool(hud.shows_grapple_cooldown()).is_true()
	var screen := hud.get_viewport().get_visible_rect()
	var expected_size := Vector2(1920, 1080) / factor
	assert_vector(screen.size).is_equal_approx(expected_size, Vector2.ONE * 0.5)
	var ring := _ring_centre(hud)
	_assert_near(ring, _screen_centre(hud), "the camera free at the scale %s" % factor)
	_assert_near(ring, camera.camera.unproject_position(TARGET_POINT), "the ray's point")
	for row: String in ["GrappleRow", "DashRow", "ModeLabel", "StaminaRow"]:
		var node := hud.get_node(NodePath("Frame/Rows/%s" % row))
		assert(node is Control, "each row of the HUD is a Control")
		var rect := (node as Control).get_global_rect()
		var where := "%s at %s, the screen %s, the scale %s" % [row, rect, screen, factor]
		assert_bool(screen.encloses(rect)).override_failure_message(where).is_true()
		assert_float(rect.size.x).override_failure_message(where).is_greater(0.0)


# TASK-12.2 (visual-e-audio.md, "O HUD do duelo" and "A guarda e o tranco na tela"): beside the
# other fighter's health, the token of its displayed state, with the shape and the colour of
# tokens_v0.tres: the windup's triangle and the guard's square in the neutral white, the active's
# diamond in vermilion, the reaction's circle in white; nothing at rest or in a recovery, and
# nothing before show_tokens(). TASK-12.3 (visual-e-audio.md, "O carregado, o parry e a finta na
# tela"): the charged's windup, the parry's window, the feint and the parried one, each with a
# shape of its own, eight in all; the stance shows its token only in the window, by the tick.
# TASK-12.4 (visual-e-audio.md, "Quebra de guarda, preparação"): the guard break's windup, an arrow
# in vermilion, nine in all; its active is the active's diamond, and the hold shows nothing.
func test_beside_the_others_health_the_hud_shows_its_token_by_shape_and_colour() -> void:
	var hud := _hud()
	hud.show_health(_match.combat, _match.fighters)
	var dummy := _match.spawn_fighter(Match.DUMMY_SLOT, multiplayer.get_unique_id())
	hud.show_at(SPENT_AT)
	assert_str(String(hud.shown_token_shape())).override_failure_message("before show_tokens") \
			.is_empty()
	var tokens := _match.tokens
	hud.show_tokens(tokens)
	hud.show_at(SPENT_AT)
	assert_str(String(hud.shown_token_shape())).override_failure_message("at rest").is_empty()
	# [action, move, the token]: the parry's stance began on the shown tick, inside its window.
	var cases: Array[Array] = [
		[FighterState.Action.WINDUP, FighterCommand.LIGHT_ATTACK, tokens.light_windup],
		[FighterState.Action.ACTIVE, FighterCommand.LIGHT_ATTACK, tokens.active],
		[FighterState.Action.BLOCK, &"", tokens.guard],
		[FighterState.Action.BLOCKSTUN, &"", tokens.guard],
		[FighterState.Action.HITSTUN, &"", tokens.reaction],
		[FighterState.Action.WINDUP, FighterCommand.CHARGED_ATTACK, tokens.charged_windup],
		[FighterState.Action.ACTIVE, FighterCommand.CHARGED_ATTACK, tokens.active],
		[FighterState.Action.PARRY, &"", tokens.parry],
		[FighterState.Action.FEINT, &"", tokens.feint],
		[FighterState.Action.PARRIED, &"", tokens.parried],
		[FighterState.Action.WINDUP, FighterCommand.GUARD_BREAK, tokens.guard_break_windup],
		[FighterState.Action.ACTIVE, FighterCommand.GUARD_BREAK, tokens.active],
	]
	var neutral := ThemeDB.get_project_theme().get_color(&"neutral_color", Hud.TOKEN_MARK_TYPE)
	var shapes: Array[StringName] = []
	for case: Array in cases:
		var action: FighterState.Action = case[0]
		var move: StringName = case[1]
		var token: TokenData = case[2]
		dummy.state.action = action
		dummy.state.action_move = move
		dummy.state.action_since = SPENT_AT
		hud.show_at(SPENT_AT)
		var which := "%s with %s" % [FighterState.Action.find_key(action), move]
		assert_str(String(hud.shown_token_shape())).override_failure_message(which).is_equal(
			String(token.hud_shape)
		)
		var expected := token.color if token.color.a > 0.0 else neutral
		var colour := hud.shown_token_colour()
		var wrong := "%s drawn in %s, expected %s" % [which, colour, expected]
		assert_bool(colour.is_equal_approx(expected)).override_failure_message(wrong).is_true()
		if not shapes.has(token.hud_shape):
			shapes.append(token.hud_shape)
	assert_int(shapes.size()).override_failure_message("two tokens share a shape").is_equal(9)
	dummy.state.action = FighterState.Action.RECOVERY
	hud.show_at(SPENT_AT)
	assert_str(String(hud.shown_token_shape())).override_failure_message("recovery").is_empty()
	for held: FighterState.Action in [FighterState.Action.GRABBING, FighterState.Action.GRABBED]:
		dummy.state.action = held
		dummy.state.action_move = &""
		hud.show_at(SPENT_AT)
		assert_str(String(hud.shown_token_shape())) \
				.override_failure_message("held: %s" % FighterState.Action.find_key(held)) \
				.is_empty()
	# The stance once its window closed: no token, as in a recovery; on the window's last tick, the
	# parry's.
	dummy.state.action = FighterState.Action.PARRY
	dummy.state.action_move = &""
	dummy.state.action_since = SPENT_AT - _match.combat.parry_window_ticks
	hud.show_at(SPENT_AT)
	assert_str(String(hud.shown_token_shape())).override_failure_message("past the window") \
			.is_empty()
	dummy.state.action_since = SPENT_AT - _match.combat.parry_window_ticks + 1
	hud.show_at(SPENT_AT)
	assert_str(String(hud.shown_token_shape())).override_failure_message("the window's end") \
			.is_equal(String(tokens.parry.hud_shape))


# The state of a fighter held by a guard break whose contact was on contact, with no tech's press:
# GRABBED from the next tick, unable to act up to the contact + 76.
func _grab(fighter: Fighter, contact: int) -> void:
	fighter.state.action = FighterState.Action.GRABBED
	fighter.state.action_since = contact + 1
	fighter.state.grabbed_tick = contact
	fighter.state.stun_until_tick = contact + VICTIM_FREE


# TASK-12.4 (visual-e-audio.md, "A quebra na cápsula": "A tela mostra 'Botão do meio!', ou o rótulo
# da tecla da quebra se ela foi remapeada, enquanto a janela do tech está aberta e o tech não veio";
# F-212): held by a guard break, from the contact + 1 to the contact + 23, the followed fighter's
# HUD calls the tech's key in the player's language; on the contact's tick, and from the hold's end
# in the stun, nothing.
func test_while_the_tech_window_is_open_the_hud_calls_the_middle_button() -> void:
	var hud := _hud()
	hud.show_health(_match.combat, _match.fighters)
	_grab(_fighter, GRABBED_AT)
	TranslationServer.set_locale("pt_BR")
	hud.show_at(GRABBED_AT)
	assert_str(hud.shown_tech_prompt()).override_failure_message("on the contact").is_empty()
	for after: int in range(1, HOLD_END):
		hud.show_at(GRABBED_AT + after)
		assert_str(hud.shown_tech_prompt()).override_failure_message("contact + %d" % after) \
				.is_equal("Botão do meio!")
	var closed: Array[int] = [HOLD_END, HOLD_END + 10]
	for after: int in closed:
		hud.show_at(GRABBED_AT + after)
		assert_str(hud.shown_tech_prompt()).override_failure_message("contact + %d" % after) \
				.is_empty()
	TranslationServer.set_locale("en")
	hud.show_at(GRABBED_AT + 5)
	assert_str(hud.shown_tech_prompt()).is_equal("Middle button!")


# The tech's press hides the call at once, before the tech counts; and the call is keyed by the
# grab (DEC-0031 §6): a rollback that takes the press back does not bring it back for that grab.
# The next grab calls again.
func test_the_tech_hides_the_call_and_no_rollback_brings_it_back_for_that_grab() -> void:
	var hud := _hud()
	hud.show_health(_match.combat, _match.fighters)
	_grab(_fighter, GRABBED_AT)
	TranslationServer.set_locale("en")
	hud.show_at(GRABBED_AT + 3)
	assert_str(hud.shown_tech_prompt()).is_equal("Middle button!")
	_fighter.state.tech_press_tick = GRABBED_AT + 4
	hud.show_at(GRABBED_AT + 4)
	assert_str(hud.shown_tech_prompt()).override_failure_message("the press").is_empty()
	_fighter.state.tech_tick = GRABBED_AT + 5
	_fighter.state.stun_until_tick = GRABBED_AT + HOLD_END
	hud.show_at(GRABBED_AT + 5)
	assert_str(hud.shown_tech_prompt()).override_failure_message("the tech").is_empty()
	_fighter.state.tech_press_tick = FighterState.NEVER
	_fighter.state.tech_tick = FighterState.NEVER
	_fighter.state.stun_until_tick = GRABBED_AT + VICTIM_FREE
	hud.show_at(GRABBED_AT + 6)
	assert_str(hud.shown_tech_prompt()).override_failure_message("back after a rollback") \
			.is_empty()
	var next := GRABBED_AT + 200
	_grab(_fighter, next)
	hud.show_at(next + 1)
	assert_str(hud.shown_tech_prompt()).override_failure_message("the next grab").is_equal(
		"Middle button!"
	)


# The call is the followed fighter's own: the other one held calls nothing on this HUD; and before
# show_health() the HUD has no combat numbers and calls nothing.
func test_only_the_followed_fighters_hold_calls_the_tech() -> void:
	var hud := _hud()
	var dummy := _match.spawn_fighter(Match.DUMMY_SLOT, multiplayer.get_unique_id())
	hud.show_health(_match.combat, _match.fighters)
	_grab(dummy, GRABBED_AT)
	hud.show_at(GRABBED_AT + 3)
	assert_str(hud.shown_tech_prompt()).override_failure_message("the other's hold").is_empty()
	var bare := _hud()
	_grab(_fighter, GRABBED_AT)
	bare.show_at(GRABBED_AT + 3)
	assert_str(bare.shown_tech_prompt()).override_failure_message("before show_health").is_empty()


# Remapped, the call names the guard break's key as the options screen does, and "!": a key by its
# label on this keyboard, another mouse button by its number; with no key, nothing to call.
func test_a_remapped_guard_break_names_its_key_and_none_calls_nothing() -> void:
	_guard_break_before = InputMap.action_get_events(GUARD_BREAK_ACTION)
	_guard_break_saved = true
	var hud := _hud()
	hud.show_health(_match.combat, _match.fighters)
	_grab(_fighter, GRABBED_AT)
	TranslationServer.set_locale("en")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_G
	InputMap.action_erase_events(GUARD_BREAK_ACTION)
	InputMap.action_add_event(GUARD_BREAK_ACTION, key)
	hud.show_at(GRABBED_AT + 3)
	var label := OptionsScreen.label_of(key, OptionsScreen.layout_of_this_pc())
	assert_str(label).is_equal("G")
	assert_str(hud.shown_tech_prompt()).is_equal("G!")
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_XBUTTON1
	InputMap.action_erase_events(GUARD_BREAK_ACTION)
	InputMap.action_add_event(GUARD_BREAK_ACTION, mouse)
	hud.show_at(GRABBED_AT + 4)
	assert_str(hud.shown_tech_prompt()).is_equal("Mouse 4!")
	InputMap.action_erase_events(GUARD_BREAK_ACTION)
	hud.show_at(GRABBED_AT + 5)
	assert_str(hud.shown_tech_prompt()).override_failure_message("no key").is_empty()
