# The GrabRig of TASK-12.4 with the names of TASK-12.5 (DEC-0061; combate.md, "A matriz no tick":
# "Os nomes no código"): the strike that descends, `air_light` (FighterCommand.AIR_LIGHT), which no
# key presses; the two stamps of the strike per impulse (FighterState.impulse_tick and
# air_light_tick); "in the air" as the combat reads it (Movement.is_airborne); the tilt of the
# blade (the last argument of Blade.slice_distance, slice_touches and segment, AttackConfig.tilt
# and CombatData.air_light_tilt_deg). The sandwich is the GuardRig's, frozen path included.
# The new names are read by reflection, by the names the design fixes, so a suite of TASK-12.5
# loads before the rules exist and fails on what is missing, one assertion at a time, instead of
# failing to parse as a whole (as test/core/fighter/grab_rig.gd did for TASK-12.4). Beside the
# names, this file stages the photo of one tick (DEC-0051 §1: a fighter reads the others only in
# the photo) and reads a Duel by the rig's own rows.
extends "res://test/core/fighter/grab_rig.gd"

## The move's ID and the command's (combate.md, "A matriz no tick": "Os nomes no código").
const AIR_LIGHT := &"air_light"
## The two stamps of the strike per impulse, by the names the design fixes (glossario.md,
## "Impulso" and "Golpe que desce").
const IMPULSE_TICK := &"impulse_tick"
const AIR_LIGHT_TICK := &"air_light_tick"
## The tilt in the attack's configuration, in rad, and in the data, in degrees.
const TILT := &"tilt"
const TILT_DEG := &"air_light_tilt_deg"
## The three answers of a yes or no question about a rule that may not exist yet.
const YES := 1
const NO := 0
const NO_SUCH_RULE := -1
## How many arguments each function of the blade takes once it takes the tilt, the last one.
const SLICE_ARGUMENTS_WITH_TILT := 8
const SEGMENT_ARGUMENTS_WITH_TILT := 5


# FighterCommand.AIR_LIGHT, or an empty name while it does not exist.
static func air_light_command() -> StringName:
	var script: Script = FighterCommand
	var constants := script.get_script_constant_map()
	var value: Variant = constants.get("AIR_LIGHT")
	if value is StringName:
		var name: StringName = value
		return name
	return &""


# The tick of the fighter's last impulse, FighterState.impulse_tick.
static func impulse_tick(state: FighterState) -> int:
	return _stamp(state, IMPULSE_TICK)


# The tick the fighter's last strike that descends fired on, FighterState.air_light_tick.
static func air_light_tick(state: FighterState) -> int:
	return _stamp(state, AIR_LIGHT_TICK)


# Whether FighterState has both stamps.
static func has_stamps() -> bool:
	var state := FighterState.new()
	return state.get(IMPULSE_TICK) is int and state.get(AIR_LIGHT_TICK) is int


# The flight's strike spent, by hand (TASK-12.5 plan: "stamp impulse_tick by hand"): an impulse
# two ticks before `tick` and a strike that descends fired one tick before it, so the impulse is
# not newer than the strike. Nothing happens while the stamps do not exist.
static func spend_strike(state: FighterState, tick: int) -> void:
	state.set(IMPULSE_TICK, tick - 2)
	state.set(AIR_LIGHT_TICK, tick - 1)


# The flight's strike free, by hand: an impulse one tick before `tick`, newer than any strike.
static func give_strike(state: FighterState, tick: int) -> void:
	state.set(IMPULSE_TICK, tick - 1)


# Whether the flight has its strike, by the design's own rule (glossario.md, "Golpe por pulo":
# impulse_tick > air_light_tick); false while the stamps do not exist.
static func strike_free(state: FighterState) -> bool:
	if not has_stamps():
		return false
	return impulse_tick(state) > air_light_tick(state)


# Movement.is_airborne(mode): YES, NO, or NO_SUCH_RULE while the function does not exist.
static func is_airborne(mode: FighterState.Mode) -> int:
	var script: Script = Movement
	if _arguments_of(script, "is_airborne") < 0:
		return NO_SUCH_RULE
	var value: Variant = script.call("is_airborne", mode)
	if value is bool:
		var airborne: bool = value
		return YES if airborne else NO
	return NO_SUCH_RULE


# The strike that descends in the combat's configuration, or null while it does not exist.
static func air_light_of(combat: CombatConfig) -> AttackConfig:
	var value: Variant = combat.attacks.get(AIR_LIGHT)
	if value is AttackConfig:
		var attack: AttackConfig = value
		return attack
	return null


# AttackConfig.tilt, in rad, or NAN while it does not exist.
static func tilt_of(attack: AttackConfig) -> float:
	var value: Variant = attack.get(TILT)
	if value is float:
		var tilt: float = value
		return tilt
	return NAN


# CombatData.air_light_tilt_deg, or NAN while it does not exist.
static func tilt_deg_of(data: CombatData) -> float:
	var value: Variant = data.get(TILT_DEG)
	if value is float:
		var degrees: float = value
		return degrees
	return NAN


# Whether Blade.slice_distance and slice_touches take the tilt.
static func slices_take_tilt() -> bool:
	var script: Script = Blade
	return (
		_arguments_of(script, "slice_distance") >= SLICE_ARGUMENTS_WITH_TILT
		and _arguments_of(script, "slice_touches") >= SLICE_ARGUMENTS_WITH_TILT
	)


# Whether Blade.segment takes the tilt.
static func segment_takes_tilt() -> bool:
	var script: Script = Blade
	return _arguments_of(script, "segment") >= SEGMENT_ARGUMENTS_WITH_TILT


# Blade.slice_distance with the tilt, in rad, as its last argument; NAN while it takes none.
static func slice_distance(
	feet: Vector3,
	swing_yaw: float,
	from: float,
	to: float,
	target: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
	tilt: float,
) -> float:
	if not slices_take_tilt():
		return NAN
	var script: Script = Blade
	var value: Variant = script.callv(
		"slice_distance",
		[feet, swing_yaw, from, to, target, combat, config, tilt],
	)
	if value is float:
		var distance: float = value
		return distance
	return NAN


# Blade.slice_touches with the tilt, in rad, as its last argument: YES, NO or NO_SUCH_RULE.
static func slice_touches(
	feet: Vector3,
	swing_yaw: float,
	from: float,
	to: float,
	target: Vector3,
	combat: CombatConfig,
	config: MovementConfig,
	tilt: float,
) -> int:
	if not slices_take_tilt():
		return NO_SUCH_RULE
	var script: Script = Blade
	var value: Variant = script.callv(
		"slice_touches",
		[feet, swing_yaw, from, to, target, combat, config, tilt],
	)
	if value is bool:
		var touches: bool = value
		return YES if touches else NO
	return NO_SUCH_RULE


# Blade.segment with the tilt, in rad, as its last argument: the hand and the tip, or an empty
# list while it takes none.
static func segment(
	feet: Vector3,
	swing_yaw: float,
	theta: float,
	combat: CombatConfig,
	tilt: float,
) -> Array[Vector3]:
	var points: Array[Vector3] = []
	if not segment_takes_tilt():
		return points
	var script: Script = Blade
	var value: Variant = script.callv("segment", [feet, swing_yaw, theta, combat, tilt])
	if value is PackedVector3Array:
		var packed: PackedVector3Array = value
		for point: Vector3 in packed:
			points.append(point)
	elif value is Array:
		var list: Array = value
		for item: Variant in list:
			if item is Vector3:
				var point: Vector3 = item
				points.append(point)
	return points


# Whether the state is in a phase of the strike that descends.
static func in_air_light(state: FighterState) -> bool:
	return Combat.swinging(state) and state.action_move == AIR_LIGHT


# One fighter's state as a line, for a message: the grab's line plus the mode and the two stamps.
static func matrix_line(state: FighterState) -> String:
	return (
		"%s, mode %s since %d, impulse %d, air_light %d, slot (%s, %d), cable %d, end %d"
		% [
			line(state),
			mode_name(state.mode),
			state.mode_since,
			impulse_tick(state),
			air_light_tick(state),
			state.buffered_command,
			state.buffered_tick,
			state.grapple_fired_tick,
			state.grapple_end_tick,
		]
	)


# The mode's name, for a message.
static func mode_name(mode: int) -> String:
	var modes: Dictionary = FighterState.Mode
	var key: Variant = modes.find_key(mode)
	if key is String:
		var name: String = key
		return name
	return "mode %d" % mode


# The photo of the next tick as the test gives it: every fighter of the duel as it is, but the
# fighter `index` with its feet at `feet` (DEC-0051 §1: a fighter reads the others only in the
# photo). Its state is its own, as the last tick left it.
static func photo_with(duel: Duel, index: int, feet: Vector3) -> TickPhoto:
	var photo := TickPhoto.new()
	for other: int in duel.fighters.size():
		var one := duel.fighter(other)
		if other == index:
			photo.add(one.fighter_name, feet, one.state().copy())
		else:
			one.snapshot(photo)
	return photo


# Runs the duel up to the tick before `tick` and then `tick` itself with a photo that shows the
# fighter `seen` at `offset` from the feet of the fighter `from`, turned by `yaw` about the
# vertical: -Z of the offset goes along the yaw, as the swing does.
static func run_staged(
	duel: Duel,
	tick: int,
	seen: int,
	from: int,
	offset: Vector3,
	yaw := 0.0,
) -> Duel.Row:
	duel.run_through(tick - 1)
	assert(duel.tick() == tick, "the staged tick %d has already run" % tick)
	var feet := duel.fighter(from).feet() + Basis(Vector3.UP, yaw) * offset
	duel.stage_photo(photo_with(duel, seen, feet))
	return duel.step()


# The ticks from `from` to `to`, inclusive, whose end state for the fighter is not in `mode`.
static func mode_violations(
	duel: Duel,
	index: int,
	from: int,
	to: int,
	mode: FighterState.Mode,
) -> Array[String]:
	var violations: Array[String] = []
	for tick: int in range(from, to + 1):
		var row := duel.row_at(tick)
		if row == null:
			violations.append("tick %d was not run" % tick)
			continue
		if row.ends[index].mode != mode:
			violations.append(
				"tick %d: fighter %d ends in %s, expected %s"
				% [tick, index, mode_name(row.ends[index].mode), mode_name(mode)]
			)
	return violations


# The ticks of the run, from `from` on, on which the fighter's combat output enters the windup
# of `move`, against the tick before (F-187: an event is the state entering it).
static func fire_ticks(duel: Duel, index: int, from: int, move: StringName) -> Array[int]:
	var ticks: Array[int] = []
	var was := false
	for row: Duel.Row in duel.rows:
		var state := row.fought[index]
		var now := state.action == FighterState.Action.WINDUP and state.action_move == move
		if now and not was and row.tick >= from:
			ticks.append(row.tick)
		was = now
	return ticks


# The first tick from `from` on whose end state for the fighter is in `mode`, or NEVER.
static func first_mode_tick(duel: Duel, index: int, from: int, mode: FighterState.Mode) -> int:
	for row: Duel.Row in duel.rows:
		if row.tick >= from and row.ends[index].mode == mode:
			return row.tick
	return FighterState.NEVER


# How many arguments a static function of a script takes; -1 while it does not exist.
static func _arguments_of(script: Script, function: String) -> int:
	for method: Dictionary in script.get_script_method_list():
		var name: String = method["name"]
		if name == function:
			var arguments: Array = method["args"]
			return arguments.size()
	return -1
