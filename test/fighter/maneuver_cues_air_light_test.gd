# Criterion 10 of TASK-12.5, the trail: the strike that descends draws the light's trail on the
# cone its blade sweeps, 45° below the hand's height (visual-e-audio.md, "O golpe que desce na
# tela": "O rastro do cone"; F-139), read as test/fighter/maneuver_cues_test.gd reads the charged's
# trail: the real Match in Sozinho with netfox's ticks by hand (test/support/netfox_ticks.gd;
# DEC-0027 §3), cues with a screen, and the mesh of the one SwingTrail. The ring goes from 0,6 to
# 2,0 m along the blade, so on the cone it spans (2,0 - 0,6) · sin 45° = 0,99 m of height, where the
# light's ring, flat at the hand's height, spans none. The colour is the light's, vermilion at
# 40 %.
extends GdUnitTestSuite

const NetfoxTicks := preload("res://test/support/netfox_ticks.gd")
const MATCH_SCENE := preload("res://match/match.tscn")

const AIR_LIGHT := &"air_light" # glossario.md, "Golpe que desce"
const LIGHT := &"light_attack" # glossario.md, "Golpe leve"
## Ticks the fighter stands before a press, so its first state is recorded.
const STAND_TICKS := 3
# combate.md, "A lâmina e o contato": the blade from 0,6 to 2,0 m; "O leve no ar: o mesmo arco,
# inclinado 45° para baixo". By hand: 1,4 · sin 45° = 0,98995 m of height on the cone.
const TILT_DEG := 45.0
const HAND_M := 0.6
const TIP_M := 2.0
const CONE_HEIGHT_M := 0.98995
const MESH_HAIR := 0.02 # m: the ring is drawn in segments
const FLAT_HAIR := 1e-3 # m: a flat ring has no height

var _match: Match
var _fighter: Fighter


func before_test() -> void:
	NetfoxTicks.reset()


func after_test() -> void:
	NetfoxTicks.reset()


# A Match in the tree with one fighter, netfox's deferred setup done; the ticks then run inside a
# physics frame (test/support/netfox_ticks.gd).
func _start() -> void:
	var node := MATCH_SCENE.instantiate()
	assert(node is Match, "match.tscn must have a Match at its root")
	_match = auto_free(node)
	add_child(_match)
	_fighter = _match.spawn_fighter(0, multiplayer.get_unique_id())
	await get_tree().process_frame
	await get_tree().physics_frame


func _stand(ticks: int) -> void:
	for _tick: int in ticks:
		_fighter.input.sample_frame(Vector2.ZERO, _fighter.state.facing_yaw)
		NetfoxTicks.run_loop()


# The box of the one swing trail on screen, in the mesh's own space; an empty box, with the case
# failed, when there is not exactly one.
func _trail_box(cues: ManeuverCues) -> AABB:
	var trails := cues.find_children("SwingTrail*", "MeshInstance3D", false, false)
	assert_int(trails.size()).override_failure_message("%d swing trails" % trails.size()) \
			.is_equal(1)
	if trails.size() != 1:
		return AABB()
	assert(trails[0] is MeshInstance3D, "a cue is a MeshInstance3D")
	var trail := trails[0] as MeshInstance3D
	var material := trail.material_override
	assert(material is StandardMaterial3D, "the trail wears a StandardMaterial3D")
	assert_str(str((material as StandardMaterial3D).albedo_color)).is_equal(
		str(Color(ManeuverCues.SWING_COLOUR, ManeuverCues.OPACITY))
	)
	return trail.mesh.get_aabb()


func test_the_height_of_the_cone_is_the_blade_times_the_sine_of_the_tilt() -> void:
	assert_float((TIP_M - HAND_M) * sin(deg_to_rad(TILT_DEG))).is_equal_approx(CONE_HEIGHT_M, 1e-5)


# Criterion 10: the fighter jumps and presses the light on the next tick; when the active begins,
# the one trail of the swing lies on the cone, spanning 0,99 m of height, in the light's vermilion.
func test_with_a_screen_the_strike_that_descends_draws_its_trail_on_the_cone() -> void:
	await _start()
	var cues := ManeuverCues.new(_match.config, true)
	_match.add_child(cues)
	cues.watch(_fighter)
	_stand(STAND_TICKS)
	_fighter.input.press_jump()
	_stand(1)
	assert_int(_fighter.state.mode).override_failure_message("the jump did not leave the floor") \
			.is_equal(FighterState.Mode.AIR)
	_fighter.input.press_light_attack()
	var light: AttackConfig = _match.combat.attacks[LIGHT]
	_stand(light.windup_ticks + 1)
	var state := _fighter.state
	var phase := "%d since %d with %s" % [state.action, state.action_since, state.action_move]
	assert_int(state.action).override_failure_message(phase).is_equal(FighterState.Action.ACTIVE)
	assert_str(String(state.action_move)).override_failure_message(phase).is_equal(
		String(AIR_LIGHT)
	)
	if state.action != FighterState.Action.ACTIVE:
		cues.free()
		return
	var box := _trail_box(cues)
	assert_float(box.size.y).override_failure_message("the trail's box is %s" % box) \
			.is_equal_approx(CONE_HEIGHT_M, MESH_HAIR)
	cues.free()


# The control: the light pressed standing draws its ring flat, at the hand's height.
func test_with_a_screen_the_light_pressed_standing_draws_a_flat_trail() -> void:
	await _start()
	var cues := ManeuverCues.new(_match.config, true)
	_match.add_child(cues)
	cues.watch(_fighter)
	_stand(STAND_TICKS)
	_fighter.input.press_light_attack()
	var light: AttackConfig = _match.combat.attacks[LIGHT]
	_stand(light.windup_ticks + 1)
	assert_int(_fighter.state.action).is_equal(FighterState.Action.ACTIVE)
	var box := _trail_box(cues)
	assert_float(box.size.y).override_failure_message("the trail's box is %s" % box) \
			.is_less(FLAT_HAIR)
	cues.free()
