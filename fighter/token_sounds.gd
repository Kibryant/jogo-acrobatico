# The sound of the combat tokens, their third channel (DEC-0031 §1 and §4; visual-e-audio.md, "Os
# três canais por estado" and "O som na tela"; TASK-12.6). Each state of the token table plays its
# sound once, by its key, when it first shows in the displayed state: the windup of the light, of
# the charged and of the guard break, the active of a blade's swing, the guard rising from rest, the
# parry's stance and the feint, each by the tick it began; and the impacts by their stamps, as the
# cues of ManeuverCues: the hit taken, the armor's muffled one when it lands in the charged's
# windup, the block, the parry that caught, the grab and the tech. The strike that descends is a
# light, and plays the light's. After every tick loop it reads the displayed state, and a key that
# already played never plays again, however many times a rollback runs its tick again; a sound is
# never undone either (DEC-0031 §6). The parry's "clang" plays once per parry, on whoever parried:
# both bodies flash, but it is one clash of two blades.
# Every sound plays on the "leitura" bus (default_bus_layout.tres) with a player of its own, so the
# voice limit, which cuts the oldest voice of a player, never cuts one (F-051 §5.1); a compressor in
# sidechain on "musica" and "ambiente" lowers them about 12 dB while it plays (DEC-0031 §4). The
# player sits on the fighter's body, panned by where it is, with no fall with the distance and no
# Doppler: Claude's v0 reading (DEC-0017; visual-e-audio.md, "O som na tela").
# A windup's sound follows its windup: its pitch goes from pitch_start to pitch_end over the
# windup's ticks, the charged's long sound rising (SoundData), and it fades out once the displayed
# state leaves that windup, for the active, a feint or a hit taken.
# Without a screen, as on the dedicated server and in the headless runs, the Match gives it no
# sounds: it creates no player and still counts. It also counts, for the SyncTest, the events the
# simulation made on its fresh ticks: there, with the rollback forced on every tick, the sounds
# presented must equal the events, as the cues do (DEC-0031 §6; rede.md §4).
class_name TokenSounds
extends Node

## What a sound answers to, part of its key.
enum Kind {
	LIGHT_WINDUP,
	CHARGED_WINDUP,
	GUARD_BREAK_WINDUP,
	SWING,
	GUARD_RAISE,
	PARRY_WINDOW,
	FEINT,
	HIT,
	BLOCK,
	PARRY,
	GRAB,
	TECH,
}

## The bus every token's sound plays on (DEC-0031 §4; default_bus_layout.tres).
const BUS := &"leitura"
## s: a windup's sound fades out over this once its windup leaves the screen, so it never ends in a
## click. Claude's v0 reading (DEC-0017).
const FADE_S := 0.06

## The sounds (sounds_v0.tres); null on a PC without a screen, where nothing plays.
var sounds: SoundsData
## Sounds presented: one per key, when its event first shows in the displayed state. It counts the
## decision to play, with or without a screen, and never the player.
var presented := 0
## Events the simulation made on its fresh ticks, one per key. On a client it sees only the
## fighters this PC simulates; the SyncTest, in Sozinho, sees them all.
var events := 0

var _fighters: Array[Fighter] = []
# The keys that played, and those the fresh ticks made, each with its stamp, to forget it once no
# rollback can bring it back.
var _played: Dictionary[String, int] = { }
var _counted: Dictionary[String, int] = { }
# The newest tick the simulation ran: a tick newer than it is fresh.
var _newest_tick := FighterState.NEVER


func _init() -> void:
	name = "TokenSounds"


func _enter_tree() -> void:
	NetworkTime.after_tick_loop.connect(_present)
	NetworkRollback.after_process_tick.connect(_count)


func _exit_tree() -> void:
	NetworkTime.after_tick_loop.disconnect(_present)
	NetworkRollback.after_process_tick.disconnect(_count)


# From now on the tokens of fighter play their sounds.
func watch(fighter: Fighter) -> void:
	_fighters.append(fighter)


func forget(fighter: Fighter) -> void:
	_fighters.erase(fighter)


# The sounds fighter's state shows now: the state in progress, by the tick it began, a windup's
# kind by its move, the active of a move that grabs having none (the hand cuts no air), and the
# guard only while it rose from rest; and every impact whose stamp the state carries, first shown
# when the cues of ManeuverCues show it. The stamps stay after their impact, so a fighter seen for
# the first time long after plays its last impacts once.
static func shown_sounds(fighter: Fighter) -> Array[Event]:
	var shown: Array[Event] = []
	var state := fighter.state
	match state.action:
		FighterState.Action.WINDUP:
			shown.append(Event.new(fighter, _windup_kind(state), state.action_since))
		FighterState.Action.ACTIVE:
			if not _grabs(fighter, state):
				shown.append(Event.new(fighter, Kind.SWING, Combat.active_began(state)))
		FighterState.Action.BLOCK:
			if _rises_from_rest(fighter, state):
				shown.append(Event.new(fighter, Kind.GUARD_RAISE, state.action_since))
		FighterState.Action.PARRY:
			shown.append(Event.new(fighter, Kind.PARRY_WINDOW, state.action_since))
		FighterState.Action.FEINT:
			shown.append(Event.new(fighter, Kind.FEINT, state.action_since))
	if state.hurt_tick != FighterState.NEVER:
		# The contact's tick, applied on the next one.
		shown.append(Event.new(fighter, Kind.HIT, state.hurt_tick, state.hurt_tick + 1))
	if state.block_tick != FighterState.NEVER:
		shown.append(Event.new(fighter, Kind.BLOCK, state.block_tick, state.block_tick + 1))
	if state.parry_tick != FighterState.NEVER:
		# Whoever parried resolves the contact on the next tick; whoever was parried plays nothing.
		shown.append(Event.new(fighter, Kind.PARRY, state.parry_tick, state.parry_tick + 1))
	if state.grabbed_tick != FighterState.NEVER:
		shown.append(Event.new(fighter, Kind.GRAB, state.grabbed_tick, state.grabbed_tick + 1))
	if state.tech_tick != FighterState.NEVER:
		shown.append(Event.new(fighter, Kind.TECH, state.tech_tick))
	return shown


## The sound of an event of kind on fighter, from the sounds given: one per kind, but the hit,
## which is the armor's muffled one while fighter's displayed state is the windup of a move with
## armor that the hit landed in (visual-e-audio.md, "Os três canais por estado": "Armadura").
static func sound_of(kind: Kind, fighter: Fighter, from: SoundsData) -> SoundData:
	match kind:
		Kind.LIGHT_WINDUP:
			return from.light_windup
		Kind.CHARGED_WINDUP:
			return from.charged_windup
		Kind.GUARD_BREAK_WINDUP:
			return from.guard_break_windup
		Kind.SWING:
			return from.swing
		Kind.GUARD_RAISE:
			return from.guard_raise
		Kind.PARRY_WINDOW:
			return from.parry_window
		Kind.FEINT:
			return from.feint
		Kind.HIT:
			return from.armor_hit if _armored(fighter) else from.hit
		Kind.BLOCK:
			return from.block
		Kind.PARRY:
			return from.parry
		Kind.GRAB:
			return from.grab
		Kind.TECH:
			return from.tech
	return null


## Whether a kind is a windup's, whose sound follows its windup.
static func is_windup(kind: Kind) -> bool:
	return (
		kind == Kind.LIGHT_WINDUP or kind == Kind.CHARGED_WINDUP or kind == Kind.GUARD_BREAK_WINDUP
	)


# The windup's kind by its move, the charged's and the guard break's by their IDs as the tokens read
# them (TokensData.for_state); any other, the light and the strike that descends, the light's.
static func _windup_kind(state: FighterState) -> Kind:
	if state.action_move == FighterCommand.CHARGED_ATTACK:
		return Kind.CHARGED_WINDUP
	if state.action_move == FighterCommand.GUARD_BREAK:
		return Kind.GUARD_BREAK_WINDUP
	return Kind.LIGHT_WINDUP


# Whether the move in progress grabs: the guard break's hand, which draws no arc and cuts no air.
static func _grabs(fighter: Fighter, state: FighterState) -> bool:
	if fighter.combat == null or not fighter.combat.attacks.has(state.action_move):
		return false
	var attack: AttackConfig = fighter.combat.attacks[state.action_move]
	return attack.grab


# Whether the guard in progress rose from rest. After a blockstun with the button still held, the
# core puts the guard up at once, as if it had risen for its ticks: its start is the stun's end
# minus the raise (Combat._end_stun), and it makes no sound, because it never went down.
static func _rises_from_rest(fighter: Fighter, state: FighterState) -> bool:
	if fighter.combat == null:
		return true
	return state.action_since + fighter.combat.guard_raise_ticks != state.stun_until_tick


# Whether the hit on fighter landed in the windup of a move with armor, which it did not stop: the
# state is still that windup, and the hurt stamp is no older than it, as the Sword's tremor reads.
static func _armored(fighter: Fighter) -> bool:
	var state := fighter.state
	if state.action != FighterState.Action.WINDUP or state.hurt_tick < state.action_since:
		return false
	if fighter.combat == null or not fighter.combat.attacks.has(state.action_move):
		return false
	var attack: AttackConfig = fighter.combat.attacks[state.action_move]
	return attack.armor


# After every tick loop, netfox's rollback included: the state on the fighters is the one the
# screen shows until the next loop.
func _present() -> void:
	for fighter: Fighter in _fighters:
		if not is_instance_valid(fighter):
			continue
		for event: Event in shown_sounds(fighter):
			if _played.has(event.key):
				continue
			_played[event.key] = event.stamp
			presented += 1
			if sounds != null:
				_play(fighter, event)
	_forget_old(_played)


# After every tick netfox simulates: on a fresh one, the events that first show on that tick.
func _count(tick: int) -> void:
	if tick <= _newest_tick:
		return
	_newest_tick = tick
	for fighter: Fighter in _fighters:
		if not is_instance_valid(fighter):
			continue
		for event: Event in shown_sounds(fighter):
			if event.shows == tick and not _counted.has(event.key):
				_counted[event.key] = tick
				events += 1
	_forget_old(_counted)


# A stamp older than netfox's history can come back from no rollback, so its key may go, unless a
# fighter still shows it: the hurt stamp stays after the hit.
func _forget_old(keys: Dictionary[String, int]) -> void:
	var oldest := NetworkRollback.history_start
	var shown: Dictionary[String, bool] = { }
	for fighter: Fighter in _fighters:
		if is_instance_valid(fighter):
			for event: Event in shown_sounds(fighter):
				shown[event.key] = true
	for key: String in keys.keys():
		if keys[key] < oldest and not shown.has(key):
			keys.erase(key)


func _play(fighter: Fighter, event: Event) -> void:
	var data := sound_of(event.kind, fighter, sounds)
	if data == null or data.stream == null:
		return
	add_child(Sound.new(fighter, event, data))


# One event of a fighter, with its key: the fighter, the kind and the stamp; and the tick it first
# shows on, the stamp itself but for an impact, resolved on a later tick.
class Event:
	var kind: Kind
	var stamp: int
	var shows: int
	var key: String


	func _init(
		fighter: Fighter,
		event_kind: Kind,
		event_stamp: int,
		first_shown := FighterState.NEVER,
	) -> void:
		kind = event_kind
		stamp = event_stamp
		shows = event_stamp if first_shown == FighterState.NEVER else first_shown
		key = "%d/%d/%d" % [fighter.get_instance_id(), event_kind, event_stamp]


# The player of one sound, a node of its own on the "leitura" bus, on the middle of the fighter's
# body while the fighter is there. It frees itself when the sound ends. A windup's sound follows its
# windup by the displayed tick, as the sword's pose does: the pitch from pitch_start on the windup's
# first tick to pitch_end on its last; once the screen shows anything else, it fades out over FADE_S
# and goes.
class Sound:
	extends AudioStreamPlayer3D

	var _fighter: Fighter
	var _data: SoundData
	var _stamp: int
	var _follows: bool
	var _windup_ticks := 1
	var _fade_left_s := -1.0


	func _init(fighter: Fighter, event: Event, data: SoundData) -> void:
		var kind_name: String = Kind.keys()[event.kind]
		name = "%sSound" % kind_name.to_pascal_case()
		_fighter = fighter
		_data = data
		_stamp = event.stamp
		_follows = TokenSounds.is_windup(event.kind)
		var move := fighter.state.action_move
		if _follows and fighter.combat != null and fighter.combat.attacks.has(move):
			var attack: AttackConfig = fighter.combat.attacks[move]
			_windup_ticks = attack.windup_ticks
		stream = data.stream
		volume_db = data.volume_db
		pitch_scale = data.pitch_start
		bus = BUS
		attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		finished.connect(queue_free)


	func _ready() -> void:
		advance(0.0)
		play(_data.start_ms / 1000.0)


	func _process(delta: float) -> void:
		advance(delta)


	## One displayed frame of delta seconds: the player follows the body, and a windup's sound its
	## windup, rising while the screen shows it and fading out once it does not. The frames call it;
	## a test may too.
	func advance(delta: float) -> void:
		_follow_body()
		if _fade_left_s < 0.0:
			if not _follows:
				return
			if _in_its_windup():
				_rise()
				return
			_fade_left_s = FADE_S
		_fade_left_s -= delta
		if _fade_left_s <= 0.0:
			queue_free()
			return
		volume_db = _data.volume_db + linear_to_db(_fade_left_s / FADE_S)


	## Whether the windup's sound has begun to fade out.
	func fading() -> bool:
		return _fade_left_s >= 0.0


	func _in_its_windup() -> bool:
		if not is_instance_valid(_fighter):
			return false
		var state := _fighter.state
		return state.action == FighterState.Action.WINDUP and state.action_since == _stamp


	# The state on screen is the one of the tick before netfox's clock: its tick into the windup,
	# from 0 on the first to windup_ticks - 1 on the last.
	func _rise() -> void:
		var into := NetworkTime.tick - 1 - _stamp
		var share := clampf(float(into) / maxi(1, _windup_ticks - 1), 0.0, 1.0)
		pitch_scale = lerpf(_data.pitch_start, _data.pitch_end, share)


	func _follow_body() -> void:
		if not is_instance_valid(_fighter) or not _fighter.is_inside_tree():
			return
		if _fighter.config != null and is_inside_tree():
			var middle := Vector3.UP * _fighter.config.capsule_height / 2.0
			global_position = _fighter.global_position + middle
